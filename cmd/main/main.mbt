///|
/// CLI shell (native / wasm / wasm-gc). Owns all I/O (INV-D6): reads source
/// files, invokes the pure doc_meta::extract pipeline, prints the feature
/// inventory and diagnostics, writes the reflect delta artifact, exits
/// nonzero when strict diagnostics are fatal.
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
      @fs.walk(
        path,
        fn(dir, files) {
          for f in files {
            if f.has_suffix(".mbt") {
              found.push("\{dir}/\{f}")
            }
          }
        },
      )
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
  if rest.length() == 0 || rest[0] != "doc-extract" {
    for l in run_demo() {
      println(l)
    }
    return
  }
  let cli_args = Array::from_iter(rest[1:].iter())
  let parsed = parse_doc_extract_args(cli_args)
  if parsed.paths.length() == 0 {
    println("usage: doc-extract <paths...> [--strict] [--out <dir>] [--module <name>]")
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
      let yaml = try {
        @doc_meta.render_delta(parsed.module_name, report.reflects)
      } catch {
        e => {
          println("delta-render-error: \{e.message()}")
          @env.exit(3)
          ""
        }
      }
      @fs.write_text("\{dir}/\{parsed.module_name}.docmeta.delta.reflect.yaml", yaml)
    }
    None => ()
  }
  if fatal {
    // strict mode: fatal diagnostics make the process exit nonzero
    @env.exit(1)
  }
}
