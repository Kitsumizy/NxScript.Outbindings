/**
 * NxScriptGDExt.cpp — GDExtension C++ wrapper for NxScript
 *
 * Uses the C API from nxscript.h (built from bindings/c/).
 * This is the recommended Godot 4 integration approach.
 *
 * Setup:
 *   1. Build the C library:  haxe bindings/c/c_binding.hxml
 *   2. Copy nxscript.h + libNxScript.* to your GDExtension project
 *   3. Add this file to your GDExtension SConstruct
 *   4. Register NxVM in your extension_init function
 *
 * GDScript usage after registration:
 *   var vm = NxVM.new()
 *   vm.run_script('func update(dt) { trace("tick " + dt) }', "game.nx")
 *   vm.set_number("delta", get_process_delta_time())
 *   vm.call("update")
 */

#include <godot_cpp/classes/ref_counted.hpp>
#include <godot_cpp/core/binder_common.hpp>
#include <godot_cpp/variant/string.hpp>
#include "nxscript.h"

using namespace godot;

class NxVM : public RefCounted {
    GDCLASS(NxVM, RefCounted)

    int vm_id = 0;

protected:
    static void _bind_methods() {
        ClassDB::bind_method(D_METHOD("run_script", "source", "name"), &NxVM::run_script);
        ClassDB::bind_method(D_METHOD("run_file",   "path"),           &NxVM::run_file);
        ClassDB::bind_method(D_METHOD("reset"),                        &NxVM::reset);

        ClassDB::bind_method(D_METHOD("set_number", "name", "value"),  &NxVM::set_number);
        ClassDB::bind_method(D_METHOD("set_string", "name", "value"),  &NxVM::set_string);
        ClassDB::bind_method(D_METHOD("set_bool",   "name", "value"),  &NxVM::set_bool);

        ClassDB::bind_method(D_METHOD("get_number", "name"),           &NxVM::get_number);
        ClassDB::bind_method(D_METHOD("get_string", "name"),           &NxVM::get_string);
        ClassDB::bind_method(D_METHOD("get_bool",   "name"),           &NxVM::get_bool);

        ClassDB::bind_method(D_METHOD("call",  "func_name"),           &NxVM::call0);
        ClassDB::bind_method(D_METHOD("call1", "func_name", "a0"),     &NxVM::call1);
        ClassDB::bind_method(D_METHOD("call2", "func_name", "a0","a1"),&NxVM::call2);

        ClassDB::bind_method(D_METHOD("define", "name", "value"),      &NxVM::define);
        ClassDB::bind_method(D_METHOD("enable_sandbox"),               &NxVM::enable_sandbox);
        ClassDB::bind_method(D_METHOD("get_error"),                    &NxVM::get_error);
    }

public:
    NxVM()  { vm_id = nxs_create(); }
    ~NxVM() { if (vm_id) nxs_free(vm_id); }

    bool run_script(String source, String name) {
        return nxs_run(vm_id, source.utf8().get_data(), name.utf8().get_data()) != 0;
    }

    bool run_file(String path) {
        return nxs_run_file(vm_id, path.utf8().get_data()) != 0;
    }

    void reset() { nxs_reset(vm_id); }

    void   set_number(String name, double v) { nxs_set_number(vm_id, name.utf8().get_data(), v); }
    void   set_string(String name, String v) { nxs_set_string(vm_id, name.utf8().get_data(), v.utf8().get_data()); }
    void   set_bool  (String name, bool v)   { nxs_set_bool  (vm_id, name.utf8().get_data(), v ? 1 : 0); }

    double get_number(String name) { return nxs_get_number(vm_id, name.utf8().get_data()); }
    String get_string(String name) { return String(nxs_get_string(vm_id, name.utf8().get_data())); }
    bool   get_bool  (String name) { return nxs_get_bool(vm_id, name.utf8().get_data()) != 0; }

    double call0(String fn) {
        int r = nxs_call0(vm_id, fn.utf8().get_data());
        double v = nxs_value_get_number(r);
        nxs_value_free(r);
        return v;
    }

    double call1(String fn, double a0) {
        int va0 = nxs_value_number(a0);
        int r   = nxs_call1(vm_id, fn.utf8().get_data(), va0);
        double v = nxs_value_get_number(r);
        nxs_value_free(va0);
        nxs_value_free(r);
        return v;
    }

    double call2(String fn, double a0, double a1) {
        int va0 = nxs_value_number(a0);
        int va1 = nxs_value_number(a1);
        int r   = nxs_call2(vm_id, fn.utf8().get_data(), va0, va1);
        double v = nxs_value_get_number(r);
        nxs_value_free(va0); nxs_value_free(va1); nxs_value_free(r);
        return v;
    }

    void   define(String name, bool value) { nxs_define(vm_id, name.utf8().get_data(), value ? 1 : 0); }
    void   enable_sandbox() { nxs_enable_sandbox(vm_id); }
    String get_error()      { return String(nxs_get_error(vm_id)); }
};
