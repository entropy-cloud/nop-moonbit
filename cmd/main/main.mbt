///|
/// CLI shell (native / wasm / wasm-gc). Owns all I/O (INV-D6): reads source
/// files, invokes the pure doc_meta::extract pipeline, prints the feature
/// inventory and diagnostics, writes the reflect delta artifact, exits
/// nonzero when strict diagnostics are fatal.

///|
/// WI37: reflect-gen subcommand. I/O only here (INV-D6): reads the spec dir
/// and .mbti file, writes the generated package file and the manifest,
/// exits nonzero on any validation failure (fail-fast, entry path printed).
async fn run_reflect_gen_cli(cli_args : Array[String]) -> Unit {
  let parsed = parse_reflect_gen_args(cli_args)
  if parsed.spec == "" || parsed.mbti == "" || parsed.out == "" {
    println(
      "usage: reflect-gen --spec <reflect-dir> --mbti <pkg.generated.mbti> --out <gen-pkg-dir> [--delta <docmeta-delta-yaml>]...",
    )
    @env.exit(2)
  }
  let files : Array[String] = []
  if @fs.exists(parsed.spec) {
    for f in @fs.readdir(parsed.spec, sort=true) {
      // docmeta delta artifacts in the spec dir are generated surfaces
      // consumed only via --delta (comment-metadata §4.2); never loaded as
      // handwritten spec documents here.
      if f.has_suffix(".docmeta.delta.reflect.yaml") {
        continue
      }
      if f.has_suffix(".yaml") {
        files.push(f)
      }
    }
  } else {
    println("reflect-gen: spec dir not found: \{parsed.spec}")
    @env.exit(2)
  }
  files.sort()
  let spec_files : Array[(String, String)] = []
  for f in files {
    let full = "\{parsed.spec}/\{f}"
    // document id = bare file name, so `after:` links use bare names (§3.1)
    spec_files.push((f, @fs.read_text(full)))
  }
  let mbti_text = @fs.read_text(parsed.mbti)
  let delta_files : Array[(String, String)] = []
  for d in parsed.delta {
    if !@fs.exists(d) {
      println("reflect-gen: delta file not found: \{d}")
      @env.exit(2)
    }
    delta_files.push((d, @fs.read_text(d)))
  }
  let (lines, failure, code) = run_reflect_gen(
    spec_files,
    delta_files,
    mbti_text,
    parsed.out,
    parsed.spec,
  )
  for l in lines {
    println(l)
  }
  match failure {
    Some(d) => {
      println(
        "reflect-gen: validation failed: \{@reflect_gen.Diag::to_string(d)}",
      )
      @env.exit(1)
    }
    None => ()
  }
  let code_path = "\{parsed.out}/gen_reflect.mbt"
  @fs.mkdir(parsed.out, recursive=true, allow_existing=true)
  @fs.write_text(code_path, code)
  // manifest lives next to the spec dir; not committed (INV-R3). Entries are
  // the canonical repo-relative artifact paths (independent of --out, which
  // may point at a scratch dir for standalone drift checks).
  let manifest_dir = "\{parsed.spec}/../_tmp"
  @fs.mkdir(manifest_dir, recursive=true, allow_existing=true)
  // normalize "reflect/../" out of the entry so paths match the repo tree
  let repo_rel_raw = "\{parsed.spec}/../src/bean_reflect/gen_reflect.mbt"
  let repo_rel = match repo_rel_raw.find("/reflect/../") {
    Some(i) => "\{repo_rel_raw[:i]}/src/bean_reflect/gen_reflect.mbt"
    None => repo_rel_raw
  }
  // committed docmeta delta artifacts are generated surfaces (INV-R3); the
  // drift check needs them listed next to the generated code file
  let delta_paths : Array[String] = []
  for d in parsed.delta {
    let norm = if d.has_prefix("./") { d[2:].to_owned() } else { d }
    delta_paths.push(norm)
  }
  @fs.write_text(
    "\{manifest_dir}/reflect_gen.manifest",
    reflect_gen_manifest(repo_rel, delta_paths),
  )
  println(
    "reflect-gen: manifest written to \{manifest_dir}/reflect_gen.manifest",
  )
}

///|
async fn collect_mbt_sources(path : String) -> Array[(String, String)] {
  let inputs : Array[(String, String)] = []
  if @fs.exists(path) {
    // file or directory; readdir on a file path fails, so probe via kind
    let is_dir = try {
      let _ = @fs.opendir(path)
      true
    } catch {
      _ => false
    }
    if is_dir {
      let found : Array[String] = []
      @fs.walk(path, fn(dir, files) {
        for f in files {
          if f.has_suffix(".mbt") {
            found.push("\{dir}/\{f}")
          }
        }
      })
      found.sort()
      for p in found {
        inputs.push((p, @fs.read_text(p)))
      }
    } else {
      inputs.push((path, @fs.read_text(path)))
    }
  } else {
    println("doc-extract: path not found: \{path}")
    @env.exit(2)
  }
  inputs
}

///|
async fn main {
  let args = @env.args()
  // argv: [program, <subcommand>, ...]
  let rest : Array[String] = if args.length() > 1 {
    Array::from_iter(args[1:].iter())
  } else {
    []
  }
  if rest.length() > 0 && rest[0] == "reflect-gen" {
    run_reflect_gen_cli(Array::from_iter(rest[1:].iter()))
    return
  }
  if rest.length() == 0 || rest[0] != "doc-extract" {
    for l in run_demo() {
      println(l)
    }
    return
  }
  let cli_args = Array::from_iter(rest[1:].iter())
  let parsed = parse_doc_extract_args(cli_args)
  if parsed.paths.length() == 0 {
    println(
      "usage: doc-extract <paths...> [--strict] [--out <dir>] [--module <name>]",
    )
    @env.exit(2)
  }
  let inputs : Array[(String, String)] = []
  for p in parsed.paths {
    let part = collect_mbt_sources(p)
    for x in part {
      inputs.push(x)
    }
  }
  let (lines, fatal) = run_doc_extract(inputs, parsed)
  for l in lines {
    println(l)
  }
  match parsed.out {
    Some(dir) => {
      let reg = @doc_meta.AttrRegistry::new()
      @doc_meta.install_builtin_codecs(reg)
      let report = @doc_meta.extract(inputs, reg, parsed.strict)
      let yaml = @doc_meta.render_delta(parsed.module_name, report.reflects) catch {
        e => {
          println("delta-render-error: \{e.message()}")
          @env.exit(3)
          ""
        }
      }
      @fs.write_text(
        "\{dir}/\{parsed.module_name}.docmeta.delta.reflect.yaml",
        yaml,
      )
    }
    None => ()
  }
  if fatal {
    // strict mode: fatal diagnostics make the process exit nonzero
    @env.exit(1)
  }
}
