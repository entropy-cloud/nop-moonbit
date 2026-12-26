///|
/// Shared doc-extract CLI logic (all targets). The platform-specific main
/// files own file I/O; everything here is pure computation over
/// (path, text) inputs plus printing helpers.

///|

///|
/// Command-line shape: `doc-extract <paths...> [--strict] [--out <dir>]
/// [--module <name>]` (default module `docmeta_fixtures`).

///|
pub(all) struct DocExtractArgs {
  mut paths : Array[String]
  mut strict : Bool
  mut out : String?
  mut module_name : String
}

///|
pub fn DocExtractArgs::default() -> DocExtractArgs {
  { paths: [], strict: false, out: None, module_name: "docmeta_fixtures", }
}

///|

///|
/// Parse `doc-extract` argv (after the subcommand token).

///|
pub fn parse_doc_extract_args(args : Array[String]) -> DocExtractArgs {
  let out = DocExtractArgs::default()
  let mut i = 0
  let n = args.length()
  while i < n {
    let a = args[i]
    if a == "--strict" {
      out.strict = true
      i += 1
    } else if a == "--out" && i + 1 < n {
      out.out = Some(args[i + 1])
      i += 2
    } else if a.has_prefix("--module=") {
      out.module_name = a[9:].to_owned()
      i += 1
    } else if a == "--module" && i + 1 < n {
      out.module_name = args[i + 1]
      i += 2
    } else {
      out.paths.push(a)
      i += 1
    }
  }
  out
}

///|
/// Run the extraction over collected (path, text) inputs. Returns the lines
/// to print (feature report, then diagnostics, then optional artifact note).
/// Pure; writing files is the caller's job.

///|
pub fn run_doc_extract(
  inputs : Array[(String, String)],
  args : DocExtractArgs,
) -> (Array[String], Bool) {
  let reg = @doc_meta.AttrRegistry::new()
  @doc_meta.install_builtin_codecs(reg)
  let report = @doc_meta.extract(inputs, reg, args.strict)
  let lines : Array[String] = []
  lines.push("feature-inventory:")
  for l in @doc_meta.feature_report(report) {
    lines.push("  \{l}")
  }
  if report.diagnostics.length() > 0 {
    lines.push("diagnostics:")
    for d in report.diagnostics {
      // file:line:col: kind: message
      lines.push("  \{d.path}:\{d.render()}")
    }
  } else {
    lines.push("diagnostics: none")
  }
  match args.out {
    Some(dir) => {
      let reg = @doc_meta.AttrRegistry::new()
      @doc_meta.install_builtin_codecs(reg)
      let report2 = @doc_meta.extract(inputs, reg, args.strict)
      let rendered : Result[String, @doc_meta.DocMetaError] = Ok(
        @doc_meta.render_delta(args.module_name, report2.reflects),
      ) catch {
        e => Err(e)
      }
      match rendered {
        Ok(yaml) => {
          lines.push(
            "delta-file: \{dir}/\{args.module_name}.docmeta.delta.reflect.yaml",
          )
          lines.push("delta-bytes: \{yaml.length()}")
        }
        Err(e) => lines.push("delta-render-error: \{e.message()}")
      }
    }
    None => lines.push("delta-file: (skipped, no --out)")
  }
  (lines, report.strict_failed)
}

///|
/// Demo behavior kept from the original CLI shell.

///|
pub fn run_demo() -> Array[String] {
  let policy = @lib.Exponential(base=100, max=1000)
  ["attempt 3 delay = \{@lib.delay_ms(policy, 3)} ms"]
}

///|
/// WI37: `reflect-gen` CLI arguments.

///|
pub(all) struct ReflectGenArgs {
  mut spec : String
  mut mbti : String
  mut out : String
}

///|
pub fn ReflectGenArgs::default() -> ReflectGenArgs {
  { spec: "", mbti: "", out: "", }
}

///|
/// Parse `reflect-gen` argv (after the subcommand token).
pub fn parse_reflect_gen_args(args : Array[String]) -> ReflectGenArgs {
  let out = ReflectGenArgs::default()
  let mut i = 0
  let n = args.length()
  while i < n {
    let a = args[i]
    if a.has_prefix("--spec=") {
      out.spec = a[7:].to_owned()
      i += 1
    } else if a == "--spec" && i + 1 < n {
      out.spec = args[i + 1]
      i += 2
    } else if a.has_prefix("--mbti=") {
      out.mbti = a[7:].to_owned()
      i += 1
    } else if a == "--mbti" && i + 1 < n {
      out.mbti = args[i + 1]
      i += 2
    } else if a.has_prefix("--out=") {
      out.out = a[6:].to_owned()
      i += 1
    } else if a == "--out" && i + 1 < n {
      out.out = args[i + 1]
      i += 2
    } else {
      // unknown tokens are rejected (fail fast)
      out.spec = ""
      out.out = "\{a}"
      return out
    }
  }
  out
}

///|
/// Run reflect_gen over collected inputs (spec dir files + .mbti text).
/// Returns printed lines. Pure; file writes and exit codes are the caller's
/// job. `failures` is set when validation fails (fail-fast diagnostic).
pub fn run_reflect_gen(
  spec_files : Array[(String, String)],
  mbti_text : String,
  out_dir : String,
  spec_label : String,
) -> (Array[String], @reflect_gen.Diag?, String) {
  let lines : Array[String] = []
  // parse documents (fail-fast on the first schema error)
  let docs : Array[@reflect_gen.Document] = []
  for f in spec_files {
    let r = @reflect_gen.try_spec(fn() raise @reflect_gen.SpecError {
      @reflect_gen.parse_document(f.0, f.1)
    })
    match r {
      Err(d) => return (lines, Some(d), "")
      Ok(doc) => docs.push(doc)
    }
  }
  if docs.length() == 0 {
    return (
      lines,
      Some({ path: out_dir, message: "no reflect yaml found in spec dir", }),
      "",
    )
  }
  let mbti = match
    @reflect_gen.try_spec(fn() raise @reflect_gen.SpecError {
      @reflect_gen.parse_mbti(mbti_text)
    }) {
    Err(d) => return (lines, Some(d), "")
    Ok(m) => m
  }
  let spec = match
    @reflect_gen.try_spec(fn() raise @reflect_gen.SpecError {
      @reflect_gen.load_spec(docs)
    }) {
    Err(d) => return (lines, Some(d), "")
    Ok(s) => s
  }
  match
    @reflect_gen.try_spec(fn() raise @reflect_gen.SpecError {
      @reflect_gen.validate_spec(spec, mbti)
      ()
    }) {
    Err(d) => return (lines, Some(d), "")
    Ok(_) => ()
  }
  let emitted = match
    @reflect_gen.try_spec(fn() raise @reflect_gen.SpecError {
      @reflect_gen.emit(spec, mbti, spec_label)
    }) {
    Err(d) => return (lines, Some(d), "")
    Ok(c) => c
  }
  let gen_rel = "\{out_dir}/gen_reflect.mbt"
  let norm = if gen_rel.has_prefix("./") {
    gen_rel[2:].to_owned()
  } else {
    gen_rel
  }
  lines.push("reflect-gen: wrote \{norm}")
  lines.push("reflect-gen: manifest line: \{norm}")
  (lines, None, emitted)
}

///|
/// Manifest text: one repo-relative generated path per line (INV-R3).
pub fn reflect_gen_manifest(gen_rel_path : String) -> String {
  "\{gen_rel_path}\n"
}
