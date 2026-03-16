package;

import nx.script.Interpreter;
import nx.script.Bytecode.Value;

/**
 * NxScriptGD — GDExtension binding for Godot 4.
 *
 * Exposes NxScript as a GDExtension so GDScript / C# scripts can
 * create and drive NxScript VMs directly from Godot nodes.
 *
 * Build:
 *   haxe bindings/gdextension/gdext_binding.hxml
 *
 * Then register in your .gdextension file:
 *   [libraries]
 *   linux.debug.x86_64   = "res://bin/libNxScriptGD.so"
 *   windows.debug.x86_64 = "res://bin/NxScriptGD.dll"
 *   macos.debug          = "res://bin/libNxScriptGD.dylib"
 *
 * GDScript usage:
 *   var nx = NxVM.new()
 *   nx.run_script('func update(dt) { trace("dt=" + dt) }', "game.nx")
 *   nx.set_number("elapsed", 0.0)
 *   # in _process(delta):
 *   nx.set_number("dt", delta)
 *   nx.call0("update")
 *
 * Note: requires godot-haxe bindings (github.com/HaxeFoundation/godot-haxe)
 * or the simpler approach of using the C binding via GDExtension C wrapper.
 *
 * ── Simpler approach: use nxscript.h directly from a GDExtension C++ project ──
 *
 * In your GDExtension C++ code:
 *   #include "nxscript.h"                     // from bindings/c/
 *   int vm = nxs_create();
 *   nxs_run_file(vm, "res://scripts/game.nx");
 *   nxs_set_number(vm, "delta", delta);
 *   nxs_call0(vm, "update");
 *
 * This is the recommended approach since it doesn't require godot-haxe.
 */

/**
 * Standalone NxVM — wraps Interpreter for use in any environment.
 * When used with godot-haxe, extend godot.RefCounted instead of nothing.
 */
class NxVM {
	var interp:Interpreter;
	var lastError:String = "";

	public function new() {
		interp = new Interpreter();
	}


	public function run_script(source:String, name:String = "script"):Bool {
		try { interp.run(source, name); return true; }
		catch (e:Dynamic) { lastError = Std.string(e); return false; }
	}

	public function run_file(path:String):Bool {
		try { interp.loadScript(path); return true; }
		catch (e:Dynamic) { lastError = Std.string(e); return false; }
	}

	public function run_dir(dir:String, recursive:Bool = false):Int {
		var count = 0;
		try {
			var files = sys.FileSystem.readDirectory(dir);
			for (f in files) if (f.endsWith(".nx")) {
				try { interp.loadScript(dir + "/" + f); count++; }
				catch (_:Dynamic) {}
			}
		} catch (_:Dynamic) {}
		return count;
	}

	public function reset():Void interp.reset_context();


	public function set_number(name:String, v:Float):Void
		interp.vm.globals.set(name, VNumber(v));

	public function set_string(name:String, v:String):Void
		interp.vm.globals.set(name, VString(v));

	public function set_bool(name:String, v:Bool):Void
		interp.vm.globals.set(name, VBool(v));

	public function set_null(name:String):Void
		interp.vm.globals.set(name, VNull);

	public function get_number(name:String):Float
		return switch (interp.vm.globals.get(name)) { case VNumber(n): n; default: 0.0; };

	public function get_string(name:String):String
		return switch (interp.vm.globals.get(name)) { case VString(s): s; default: ""; };

	public function get_bool(name:String):Bool
		return switch (interp.vm.globals.get(name)) { case VBool(b): b; default: false; };


	/** Call with no args. Returns number result or 0.0. */
	public function call0(name:String):Float {
		var r = interp.safeCall(name, []);
		return r == null ? 0.0 : switch (r) { case VNumber(n): n; default: 0.0; };
	}

	/** Call with one Float arg. */
	public function call1f(name:String, a:Float):Float {
		var r = interp.safeCall(name, [VNumber(a)]);
		return r == null ? 0.0 : switch (r) { case VNumber(n): n; default: 0.0; };
	}

	/** Call with two Float args. */
	public function call2f(name:String, a:Float, b:Float):Float {
		var r = interp.safeCall(name, [VNumber(a), VNumber(b)]);
		return r == null ? 0.0 : switch (r) { case VNumber(n): n; default: 0.0; };
	}

	/** Call with one String arg, returns String. */
	public function call1s(name:String, a:String):String {
		var r = interp.safeCall(name, [VString(a)]);
		return r == null ? "" : switch (r) { case VString(s): s; case VNumber(n): Std.string(n); default: ""; };
	}


	public function define(name:String, value:Bool = true):Void
		interp.defines.set(name, value);


	public function enable_sandbox():Void interp.enableSandbox();


	public function get_error():String return lastError;
	public function clear_error():Void lastError = "";


	/**
	 * Register a Haxe/GDScript callback so scripts can call it.
	 * The function receives and returns Dynamic values.
	 *
	 * Example (Haxe host):
	 *   vm.register_func("spawnEnemy", 1, (args) -> {
	 *       var x = args[0];  // Float
	 *       spawnAt(x);
	 *       return null;
	 *   });
	 */
	public function register_func(name:String, arity:Int, fn:Array<Dynamic>->Dynamic):Void {
		interp.register(name, arity, function(args:Array<Value>):Value {
			var haxeArgs = args.map(a -> interp.vm.valueToHaxe(a));
			var result = fn(haxeArgs);
			return result == null ? VNull : interp.vm.haxeToValue(result);
		});
	}

	static function main() {} // library, no entry point
}
