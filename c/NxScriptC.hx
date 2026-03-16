package;

import nx.binding.NxBinding;
import nx.script.Bytecode.Value;

/**
 * NxScriptC — C-export layer over NxBinding.
 *
 * Every function here is a thin @:expose wrapper that delegates to NxBinding.
 * All actual logic lives in src/nx/binding/NxBinding.hx.
 *
 * Build: haxe bindings/c/c_binding.hxml
 */
class NxScriptC {


	@:expose("nxs_create")
	public static function nxs_create():Int
		return NxBinding.allocate();

	@:expose("nxs_free")
	public static function nxs_free(id:Int):Void
		NxBinding.release(id);

	@:expose("nxs_reset")
	public static function nxs_reset(id:Int):Void {
		var b = NxBinding.get(id);
		if (b != null) b.reset();
	}


	@:expose("nxs_run")
	public static function nxs_run(id:Int, source:String, name:String):Int {
		var b = NxBinding.get(id);
		return (b != null && b.runSource(source, name)) ? 1 : 0;
	}

	@:expose("nxs_run_file")
	public static function nxs_run_file(id:Int, path:String):Int {
		var b = NxBinding.get(id);
		return (b != null && b.runFile(path)) ? 1 : 0;
	}

	@:expose("nxs_run_dir")
	public static function nxs_run_dir(id:Int, dir:String, recursive:Int):Int {
		var b = NxBinding.get(id);
		return b != null ? b.runDir(dir, recursive != 0) : 0;
	}


	@:expose("nxs_set_number") public static function nxs_set_number(id:Int, n:String, v:Float):Void { var b = NxBinding.get(id); if (b != null) b.setNumber(n, v); }
	@:expose("nxs_set_string") public static function nxs_set_string(id:Int, n:String, v:String):Void { var b = NxBinding.get(id); if (b != null) b.setString(n, v); }
	@:expose("nxs_set_bool")   public static function nxs_set_bool  (id:Int, n:String, v:Int):Void   { var b = NxBinding.get(id); if (b != null) b.setBool(n, v != 0); }
	@:expose("nxs_set_null")   public static function nxs_set_null  (id:Int, n:String):Void           { var b = NxBinding.get(id); if (b != null) b.setNull(n); }

	@:expose("nxs_get_number") public static function nxs_get_number(id:Int, n:String):Float  { var b = NxBinding.get(id); return b != null ? b.getNumber(n) : 0.0; }
	@:expose("nxs_get_string") public static function nxs_get_string(id:Int, n:String):String { var b = NxBinding.get(id); return b != null ? b.getString(n) : ""; }
	@:expose("nxs_get_bool")   public static function nxs_get_bool  (id:Int, n:String):Int    { var b = NxBinding.get(id); return (b != null && b.getBool(n)) ? 1 : 0; }


	@:expose("nxs_call0")
	public static function nxs_call0(id:Int, fn:String):Int {
		var b = NxBinding.get(id); if (b == null) return 0;
		return b.storeValue(b.call(fn, []));
	}
	@:expose("nxs_call1")
	public static function nxs_call1(id:Int, fn:String, a0:Int):Int {
		var b = NxBinding.get(id); if (b == null) return 0;
		return b.storeValue(b.call(fn, [b.loadValue(a0)]));
	}
	@:expose("nxs_call2")
	public static function nxs_call2(id:Int, fn:String, a0:Int, a1:Int):Int {
		var b = NxBinding.get(id); if (b == null) return 0;
		return b.storeValue(b.call(fn, [b.loadValue(a0), b.loadValue(a1)]));
	}
	@:expose("nxs_call3")
	public static function nxs_call3(id:Int, fn:String, a0:Int, a1:Int, a2:Int):Int {
		var b = NxBinding.get(id); if (b == null) return 0;
		return b.storeValue(b.call(fn, [b.loadValue(a0), b.loadValue(a1), b.loadValue(a2)]));
	}
	@:expose("nxs_call4")
	public static function nxs_call4(id:Int, fn:String, a0:Int, a1:Int, a2:Int, a3:Int):Int {
		var b = NxBinding.get(id); if (b == null) return 0;
		return b.storeValue(b.call(fn, [b.loadValue(a0), b.loadValue(a1), b.loadValue(a2), b.loadValue(a3)]));
	}


	@:expose("nxs_value_number") public static function nxs_value_number(n:Float):Int   { var b = _anyVm(); return b != null ? b.storeValue(VNumber(n)) : 0; }
	@:expose("nxs_value_string") public static function nxs_value_string(s:String):Int  { var b = _anyVm(); return b != null ? b.storeValue(VString(s)) : 0; }
	@:expose("nxs_value_bool")   public static function nxs_value_bool(v:Int):Int        { var b = _anyVm(); return b != null ? b.storeValue(VBool(v != 0)) : 0; }
	@:expose("nxs_value_null")   public static function nxs_value_null():Int             { var b = _anyVm(); return b != null ? b.storeValue(VNull) : 0; }
	@:expose("nxs_value_free")   public static function nxs_value_free(id:Int, val:Int):Void { var b = NxBinding.get(id); if (b != null) b.freeValue(val); }

	@:expose("nxs_value_get_number")
	public static function nxs_value_get_number(id:Int, val:Int):Float {
		var b = NxBinding.get(id); if (b == null) return 0.0;
		return switch (b.loadValue(val)) { case VNumber(n): n; default: 0.0; };
	}
	@:expose("nxs_value_get_string")
	public static function nxs_value_get_string(id:Int, val:Int):String {
		var b = NxBinding.get(id); if (b == null) return "";
		return switch (b.loadValue(val)) { case VString(s): s; default: ""; };
	}
	@:expose("nxs_value_get_bool")
	public static function nxs_value_get_bool(id:Int, val:Int):Int {
		var b = NxBinding.get(id); if (b == null) return 0;
		return switch (b.loadValue(val)) { case VBool(v): v ? 1 : 0; default: 0; };
	}
	@:expose("nxs_value_type")
	public static function nxs_value_type(id:Int, val:Int):String {
		var b = NxBinding.get(id); if (b == null) return "null";
		return switch (b.loadValue(val)) {
			case VNumber(_): "number"; case VString(_): "string"; case VBool(_): "bool";
			case VNull: "null"; case VArray(_): "array"; case VDict(_): "dict";
			case VFunction(_, _) | VNativeFunction(_, _, _): "function";
			case VClass(_): "class"; case VInstance(_, _, _): "instance";
			case VNativeObject(_): "object"; default: "unknown";
		};
	}


	@:expose("nxs_define")
	public static function nxs_define(id:Int, name:String, value:Int):Void {
		var b = NxBinding.get(id); if (b != null) b.define(name, value != 0);
	}

	@:expose("nxs_enable_sandbox")
	public static function nxs_enable_sandbox(id:Int):Void {
		var b = NxBinding.get(id); if (b != null) b.enableSandbox();
	}

	@:expose("nxs_get_error")
	public static function nxs_get_error(id:Int):String {
		var b = NxBinding.get(id); return b != null ? b.lastError : "";
	}

	@:expose("nxs_clear_error")
	public static function nxs_clear_error(id:Int):Void {
		var b = NxBinding.get(id); if (b != null) b.lastError = "";
	}

	@:expose("nxs_register_string_callback")
	public static function nxs_register_string_callback(id:Int, name:String, arity:Int, fn:String->String):Void {
		var b = NxBinding.get(id); if (b != null) b.registerStringCallback(name, arity, fn);
	}

	// value handles not tied to a vm (helper for call args)
	static function _anyVm():NxBinding {
		var keys = [for (k in NxBinding.vms.keys()) k]; // need a vm to store, use first
		return keys.length > 0 ? NxBinding.vms.get(keys[0]) : null;
	}

	static function main() {} // library
}
