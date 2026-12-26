// driver-config.mjs — config driver channel of the incubation Nop reference
// recorder (WI11; driver contract drivers/config/bootstrap.md §b).
//
// The config surface's observable behavior is produced by BOOTING the fixed
// Nop reference with a declared override group and then probing the running
// (or failed-to-boot) server. The driver therefore OWNS the boot lifecycle:
// record/verify never rely on the operator's default server for config cases.
//
// Group semantics (per drivers/config/bootstrap.md §b): all cases that share
// profile.config.group MUST declare an identical config block; the driver
// boots exactly once per group (boot batching). verify.mjs runs config cases
// group by group AFTER all non-config cases (which travel on the operator's
// default boot), stopping the server between groups.
//
// Boot command (contract §b): the nop-ib dev launcher is spawned directly
//   <home>/nop-ib/bin/ib-run-dev nop-auth/nop-auth-app ""
//     --framework quarkus --profile dev --port <port> --start
// with the environment augmented as
//   JAVA_TOOL_OPTIONS = "-Dnop.web.render-mode=flux" + sysProps as -Dk=v
//   <profile.config.env entries as verbatim process env>
// (e2e-server.sh overwrites JAVA_TOOL_OPTIONS with its own jvm_options, so it
// cannot carry override groups; the launcher invocation above replicates the
// script's nop-ib branch, live verified WI11).
//
// System properties take effect through Nop's SysPropertyConfigSourceLoader,
// env entries through EnvConfigSourceLoader; both outrank application.yaml
// (ConfigStarter precedence: env > sysprop > bootstrap.yaml). Env var names
// follow StringHelper.configVarToEnv: '.' -> '_', '-' -> '__', '_' -> '___'
// (live verified WI11: NOP_GRAPHQL_SCHEMA__INTROSPECTION_ENABLED=false
// disables introspection; the single-underscore form does not).
//
// Boot-failure caliber: for profile.config.bootOutcome = "boot-fail" the
// driver starts the server, waits for readiness to NOT occur (the nop-ib
// launcher exits nonzero once its own health budget expires) and returns a
// deterministic structured result
//   { boot: "boot-fail", ready: false, errorCodes: [...], bootCommand }
// where errorCodes are the unique `errorCode=<token>` occurrences in the
// LAST boot segment of the dev app.log (log lines carry timestamps and are
// never part of the snapshot; only the errorCode token list is).
//
// Probe steps (bootOutcome "ready") reuse the §4 http request envelope and
// produce the same {status, headers:{content-type}, body} response envelope
// as the http driver — assertion vocabulary identical.

import { spawn } from 'child_process';
import { readFile } from 'fs/promises';
import path from 'path';
import { createHttpDriver } from './driver-http.mjs';

const RENDER_MODE_FLAG = '-Dnop.web.render-mode=flux';
export const BOOT_MODULE = 'nop-auth/nop-auth-app';
export const BASE_PORT = 8080;
export const READY_TIMEOUT_MS = 150000;
const READY_POLL_MS = 2000;
const LAUNCHER_TIMEOUT_MS = 200000;
const STOP_TIMEOUT_MS = 60000;
const READY_CODES = new Set([200, 302, 401, 403]);

export function ibRunDevPath(home = process.env.HOME) {
  return path.join(home, 'nop-ib', 'bin', 'ib-run-dev');
}

// Merged JAVA_TOOL_OPTIONS value for the declared sysProps (render-mode flag
// is always first, mirroring e2e-server.sh jvm_options).
export function javaToolOptionsOf(config) {
  const sysProps = config.sysProps || {};
  return [RENDER_MODE_FLAG, ...Object.keys(sysProps).map((k) => `-D${k}=${sysProps[k]}`)].join(' ');
}

// Exact boot command string for the declared overrides (record-meta pin).
export function bootCommandOf(config, port) {
  return `JAVA_TOOL_OPTIONS="${javaToolOptionsOf(config)}" ${ibRunDevPath()} ${BOOT_MODULE} "" ` +
    `--framework quarkus --profile dev --port ${port} --start`;
}

function childEnv(config) {
  return {
    ...process.env,
    JAVA_TOOL_OPTIONS: javaToolOptionsOf(config),
    ...(config.env || {}),
  };
}

function spawnLauncher(args, config, cwd, timeoutMs) {
  return new Promise((resolve, reject) => {
    const child = spawn(ibRunDevPath(), args, {
      cwd,
      env: childEnv(config),
      stdio: ['ignore', 'pipe', 'pipe'],
    });
    let out = '';
    const timer = setTimeout(() => {
      child.kill('SIGKILL');
      reject(new Error(`nop-ib launcher timed out after ${timeoutMs}ms`));
    }, timeoutMs);
    child.stdout.on('data', (d) => {
      out += d;
    });
    child.stderr.on('data', (d) => {
      out += d;
    });
    child.on('error', (e) => {
      clearTimeout(timer);
      const err = new Error(`cannot spawn nop-ib launcher: ${e.message}`);
      err.notRun = true;
      err.reason = 'host-unavailable';
      reject(err);
    });
    child.on('close', (code) => {
      clearTimeout(timer);
      resolve({ code, out });
    });
  });
}

// Read the LAST boot segment of the nop-ib dev app.log and extract the
// deterministic errorCode token list (unique, first-appearance order). The
// log is append-only across boots; the segment boundary is the last
// `Picked up JAVA_TOOL_OPTIONS` line (printed at the very start of every JVM).
export async function bootErrorCodes(
  nopDir,
  logRel = '_tmp/nop-ib/dev/nop-auth/nop-auth-app/app.log',
) {
  let text;
  try {
    text = await readFile(path.join(nopDir, logRel), 'utf8');
  } catch {
    throw new Error(`boot log not readable: ${path.join(nopDir, logRel)}`);
  }
  const marker = 'Picked up JAVA_TOOL_OPTIONS';
  const start = text.lastIndexOf(marker);
  const segment = start >= 0 ? text.slice(start) : text;
  const codes = [];
  for (const m of segment.matchAll(/errorCode=([A-Za-z0-9._-]+)/g)) {
    if (!codes.includes(m[1])) codes.push(m[1]);
  }
  return codes;
}

export function createConfigDriver({ nopDir, baseUrl, port = 8080, fetchImpl = fetch } = {}) {
  const http = createHttpDriver({ baseUrl, fetchImpl });
  let booted = false;
  return {
    // Boot one override group. Throws notRun(host-unavailable) when the
    // launcher cannot run or a ready group never becomes ready.
    async bootGroup(config) {
      // Always clear the port first: an operator-started default server (or
      // a leftover from a previous batch) would otherwise keep serving 8080
      // and silently shadow the group boot (WI11 verify finding).
      await this.stopServer();
      booted = true;
      const args = [
        BOOT_MODULE,
        '',
        '--framework',
        'quarkus',
        '--profile',
        'dev',
        '--port',
        String(port),
        '--start',
      ];
      const outcome = config.bootOutcome || 'ready';
      await spawnLauncher(args, config, nopDir, LAUNCHER_TIMEOUT_MS);
      if (outcome === 'boot-fail') {
        const codes = await bootErrorCodes(nopDir);
        return { boot: 'boot-fail', ready: false, errorCodes: codes };
      }
      const deadline = Date.now() + READY_TIMEOUT_MS;
      for (;;) {
        try {
          const res = await fetchImpl(new URL('/', baseUrl), { method: 'GET' });
          if (READY_CODES.has(res.status)) return { boot: 'ready', ready: true };
        } catch {
          /* not up yet */
        }
        if (Date.now() > deadline) {
          const err = new Error(
            `server did not become ready within ${READY_TIMEOUT_MS}ms (group '${config.group}')`,
          );
          err.notRun = true;
          err.reason = 'host-unavailable';
          throw err;
        }
        await new Promise((r) => setTimeout(r, READY_POLL_MS));
      }
    },
    async stopServer() {
      booted = false;
      await spawnLauncher([BOOT_MODULE, '--stop'], {}, nopDir, STOP_TIMEOUT_MS);
    },
    async runStep({ caseDir, step, caseId, context }) {
      const action = step.action;
      if (action === 'config.boot') {
        if (!booted) throw new Error('config.boot step ran without a preceding bootGroup call');
        const codes = await bootErrorCodes(nopDir);
        return { boot: 'boot-fail', ready: false, errorCodes: codes };
      }
      if (action === 'config.probe') {
        // Same §4 envelope rules as the http driver.
        return http.runStep({ caseDir, step, caseId, context });
      }
      throw new Error(
        `config driver: step action '${action}' outside the frozen vocabulary (config.probe|config.boot)`,
      );
    },
  };
}
