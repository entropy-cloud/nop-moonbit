// generated from examples/prototypes/bean_registry/reflect -- do not edit
// GENERATED FILE: produced by `moon run cmd/main -- reflect-gen`.
// Edit the reflect spec, not this file (INV-R2).

///|
fn expect_arity(
  args : Array[@engine.Value],
  n : Int32,
  label : String,
) -> Unit raise @engine.EvalError {
  if args.length() != n {
    raise @engine.EvalError::TypeMismatch(
      "\{label}: expected \{n} args, got \{args.length()}",
    )
  }
}

///|
fn arg_string(
  args : Array[@engine.Value],
  i : Int32,
) -> String raise @engine.EvalError {
  match args[i] {
    @engine.VStr(s) => s
    _ => raise @engine.EvalError::TypeMismatch("arg \{i} expects String")
  }
}

///|
fn arg_int(
  args : Array[@engine.Value],
  i : Int32,
) -> Int32 raise @engine.EvalError {
  match args[i] {
    @engine.VInt(i) => i
    _ => raise @engine.EvalError::TypeMismatch("arg \{i} expects Int")
  }
}

///|
fn array_tail(args : Array[@engine.Value]) -> Array[@engine.Value] {
  let out : Array[@engine.Value] = []
  for i, v in args {
    if i > 0 {
      out.push(v)
    }
  }
  out
}

///|
fn self_obj(
  args : Array[@engine.Value],
  label : String,
) -> &@engine.BeanOps raise @engine.EvalError {
  match args[0] {
    @engine.VObj(o) => o
    _ =>
      raise @engine.EvalError::TypeMismatch(
        "\{label}: self must be a registered object",
      )
  }
}

///|
pub(all) struct ConfigOps(@owner.Config)

///|
pub impl @engine.BeanOps for ConfigOps with fn type_name(self) {
  ignore(self)
  "Config"
}

///|
pub impl @engine.BeanOps for ConfigOps with fn get_prop(self, name) {
  match name {
    "region" => @engine.VStr(self.0.region)
    "retries" => @engine.VInt(self.0.retries)
    _ => raise @engine.EvalError::UndefinedMember(name)
  }
}

///|
pub impl @engine.BeanOps for ConfigOps with fn set_prop(self, name, v) {
  ignore(self)
  ignore(v)
  raise @engine.EvalError::UndefinedMember(name)
}

///|
pub impl @engine.BeanOps for ConfigOps with fn call_method(self, name, args) {
  ignore(self)
  ignore(args)
  raise @engine.EvalError::UndefinedMember(name)
}

///|
pub(all) struct DeviceOps(@owner.Device)

///|
pub impl @engine.BeanOps for DeviceOps with fn type_name(self) {
  ignore(self)
  "Device"
}

///|
pub impl @engine.BeanOps for DeviceOps with fn get_prop(self, name) {
  match name {
    "config" => @engine.VObj(ConfigOps(self.0.config) as &@engine.BeanOps)
    "id" => @engine.VStr(self.0.id)
    "name" => @engine.VStr(self.0.name)
    "shadow" => @engine.VObj(DeviceShadowOps(self.0.shadow) as &@engine.BeanOps)
    _ => raise @engine.EvalError::UndefinedMember(name)
  }
}

///|
pub impl @engine.BeanOps for DeviceOps with fn set_prop(self, name, v) {
  match name {
    "name" =>
      self.0.name = match v {
        @engine.VStr(s) => s
        _ => raise @engine.EvalError::TypeMismatch("Device.name expects String")
      }
    _ => raise @engine.EvalError::UndefinedMember(name)
  }
}

///|
pub impl @engine.BeanOps for DeviceOps with fn call_method(self, name, args) {
  match name {
    "rename" => {
      expect_arity(args, 1, "Device.rename")
      let _ = self.0.rename(arg_string(args, 0)) catch {
        _ => raise @engine.EvalError::TypeMismatch("Device.rename failed")
      }
      @engine.VNull
    }
    _ => raise @engine.EvalError::UndefinedMember(name)
  }
}

///|
pub(all) struct DeviceShadowOps(@owner.DeviceShadow)

///|
pub impl @engine.BeanOps for DeviceShadowOps with fn type_name(self) {
  ignore(self)
  "DeviceShadow"
}

///|
pub impl @engine.BeanOps for DeviceShadowOps with fn get_prop(self, name) {
  match name {
    "desired" => @engine.VObj(@engine.map_projection(self.0.desired))
    "reported" => @engine.VObj(@engine.map_projection(self.0.reported))
    "version" => @engine.VInt(self.0.version)
    _ => raise @engine.EvalError::UndefinedMember(name)
  }
}

///|
pub impl @engine.BeanOps for DeviceShadowOps with fn set_prop(self, name, v) {
  ignore(self)
  ignore(v)
  raise @engine.EvalError::UndefinedMember(name)
}

///|
pub impl @engine.BeanOps for DeviceShadowOps with fn call_method(
  self,
  name,
  args,
) {
  ignore(self)
  ignore(args)
  raise @engine.EvalError::UndefinedMember(name)
}

///|
fn default_DeviceShadow() -> @owner.DeviceShadow {
  { reported: Map([]), desired: Map([]), version: 0, }
}

///|
pub fn t_meta() -> Array[@engine.PropMeta] {
  [
    {
      type_name: "Config",
      name: "region",
      access: @engine.PRead,
      doc: "",
      annotations: [],
    },
    {
      type_name: "Config",
      name: "retries",
      access: @engine.PRead,
      doc: "",
      annotations: [],
    },
    {
      type_name: "Device",
      name: "config",
      access: @engine.PRead,
      doc: "",
      annotations: [
        { name: "Audited", args: Map([("level", "strict")]), },
        { name: "DeltaMarked", args: Map([]), },
      ],
    },
    {
      type_name: "Device",
      name: "id",
      access: @engine.PRead,
      doc: "",
      annotations: [
        { name: "Audited", args: Map([("level", "strict")]), },
        { name: "DeltaMarked", args: Map([]), },
      ],
    },
    {
      type_name: "Device",
      name: "name",
      access: @engine.PReadWrite,
      doc: "",
      annotations: [
        { name: "Audited", args: Map([("level", "strict")]), },
        { name: "DeltaMarked", args: Map([]), },
      ],
    },
    {
      type_name: "Device",
      name: "shadow",
      access: @engine.PRead,
      doc: "",
      annotations: [
        { name: "Audited", args: Map([("level", "strict")]), },
        { name: "DeltaMarked", args: Map([]), },
      ],
    },
    {
      type_name: "DeviceShadow",
      name: "desired",
      access: @engine.PRead,
      doc: "",
      annotations: [],
    },
    {
      type_name: "DeviceShadow",
      name: "reported",
      access: @engine.PRead,
      doc: "",
      annotations: [],
    },
    {
      type_name: "DeviceShadow",
      name: "version",
      access: @engine.PRead,
      doc: "",
      annotations: [],
    },
  ]
}

///|
pub fn t_bindings() -> Array[@engine.Binding] {
  [
    {
      key: "Device.config",
      arity: 1,
      f: fn(args) raise @engine.EvalError {
        self_obj(args, "Device.config").get_prop("config")
      },
    },
    {
      key: "Device.id",
      arity: 1,
      f: fn(args) raise @engine.EvalError {
        self_obj(args, "Device.id").get_prop("id")
      },
    },
    {
      key: "Device.name",
      arity: 1,
      f: fn(args) raise @engine.EvalError {
        self_obj(args, "Device.name").get_prop("name")
      },
    },
    {
      key: "Device.shadow",
      arity: 1,
      f: fn(args) raise @engine.EvalError {
        self_obj(args, "Device.shadow").get_prop("shadow")
      },
    },
    {
      key: "Device.rename",
      arity: 2,
      f: fn(args) raise @engine.EvalError {
        expect_arity(args, 2, "Device.rename")
        self_obj(args, "Device.rename").call_method("rename", array_tail(args))
      },
    },
  ]
}

///|
pub fn t_functions() -> Array[@engine.FnEntry] {
  [
    {
      name: "SUM",
      ns: "",
      arity: 2,
      raises: false,
      f: fn(args) raise @engine.EvalError {
        expect_arity(args, 2, "eval_sum")
        let r = @owner.eval_sum(arg_int(args, 0), arg_int(args, 1)) catch {
          _ => raise @engine.EvalError::TypeMismatch("eval_sum failed")
        }
        @engine.VInt(r)
      },
    },
    {
      name: "THRESHOLD",
      ns: "math",
      arity: 2,
      raises: true,
      f: fn(args) raise @engine.EvalError {
        expect_arity(args, 2, "eval_threshold")
        let r = @owner.eval_threshold(arg_int(args, 0), arg_int(args, 1)) catch {
          _ => raise @engine.EvalError::TypeMismatch("eval_threshold failed")
        }
        @engine.VInt(r)
      },
    },
  ]
}

///|
pub fn build_iot_device_registry() -> @engine.BeanRegistry {
  let reg = @engine.BeanRegistry::new()
  let b0 = @owner.Config::{ region: "cn-east", retries: 3, }
  reg.register("Config", @engine.VObj(ConfigOps(b0) as &@engine.BeanOps))
  let b1 = @owner.Device::{
    config: b0,
    id: "",
    name: "",
    shadow: default_DeviceShadow(),
    hidden_note: "",
  }
  reg.register("Device", @engine.VObj(DeviceOps(b1) as &@engine.BeanOps))
  reg
}
