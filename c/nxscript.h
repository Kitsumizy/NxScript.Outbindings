/**
 * nxscript.h — C API for NxScript
 *
 * Include this in your C/C++ project after linking libNxScript.
 *
 * Basic usage:
 *
 *   #include "nxscript.h"
 *
 *   int vm = nxs_create();
 *   nxs_run(vm, "func greet(name) { return 'Hello ' + name }", "greeting.nx");
 *
 *   int arg = nxs_value_string("world");
 *   int result = nxs_call1(vm, "greet", arg);
 *   printf("%s\n", nxs_value_get_string(result)); // Hello world
 *
 *   nxs_value_free(arg);
 *   nxs_value_free(result);
 *   nxs_free(vm);
 */

#ifndef NXSCRIPT_H
#define NXSCRIPT_H

#ifdef __cplusplus
extern "C" {
#endif

#ifdef _WIN32
  #ifdef NXSCRIPT_EXPORTS
    #define NXS_API __declspec(dllexport)
  #else
    #define NXS_API __declspec(dllimport)
  #endif
#else
  #define NXS_API __attribute__((visibility("default")))
#endif

/* ── Types ──────────────────────────────────────────────────────────── */

/** VM handle — integer ID returned by nxs_create() */
typedef int NxsVM;

/** Value handle — integer ID for script values (numbers, strings, etc.) */
typedef int NxsValue;

/* ── VM Lifecycle ────────────────────────────────────────────────────── */

/** Create a new VM. Returns VM handle. */
NXS_API NxsVM  nxs_create(void);

/** Destroy a VM and release resources. */
NXS_API void   nxs_free(NxsVM vm);

/**
 * Reset runtime state while preserving static globals and class registrations.
 * Use between game levels, scene reloads, etc.
 */
NXS_API void   nxs_reset(NxsVM vm);

/* ── Script Execution ────────────────────────────────────────────────── */

/** Run a script string. Returns 1 on success, 0 on error. */
NXS_API int    nxs_run(NxsVM vm, const char* source, const char* scriptName);

/** Load and run a script file. Returns 1 on success, 0 on error. */
NXS_API int    nxs_run_file(NxsVM vm, const char* path);

/** Load all .nx files in a directory. Returns count of loaded files. */
NXS_API int    nxs_run_dir(NxsVM vm, const char* dir, int recursive);

/* ── Calling Script Functions ────────────────────────────────────────── */

/** Call a script function with 0..4 arguments. Returns a NxsValue handle (0 = null/error). */
NXS_API NxsValue nxs_call0(NxsVM vm, const char* funcName);
NXS_API NxsValue nxs_call1(NxsVM vm, const char* funcName, NxsValue a0);
NXS_API NxsValue nxs_call2(NxsVM vm, const char* funcName, NxsValue a0, NxsValue a1);
NXS_API NxsValue nxs_call3(NxsVM vm, const char* funcName, NxsValue a0, NxsValue a1, NxsValue a2);
NXS_API NxsValue nxs_call4(NxsVM vm, const char* funcName, NxsValue a0, NxsValue a1, NxsValue a2, NxsValue a3);

/* ── Globals ─────────────────────────────────────────────────────────── */

NXS_API void   nxs_set_number(NxsVM vm, const char* name, double value);
NXS_API void   nxs_set_string(NxsVM vm, const char* name, const char* value);
NXS_API void   nxs_set_bool  (NxsVM vm, const char* name, int value);
NXS_API void   nxs_set_null  (NxsVM vm, const char* name);

NXS_API double      nxs_get_number(NxsVM vm, const char* name);
NXS_API const char* nxs_get_string(NxsVM vm, const char* name);
NXS_API int         nxs_get_bool  (NxsVM vm, const char* name);

/* ── Value Handles ───────────────────────────────────────────────────── */

/** Create value handles to pass as function arguments */
NXS_API NxsValue nxs_value_number(double n);
NXS_API NxsValue nxs_value_string(const char* s);
NXS_API NxsValue nxs_value_bool  (int b);
NXS_API NxsValue nxs_value_null  (void);

/** Extract values from handles returned by nxs_call* */
NXS_API double      nxs_value_get_number(NxsValue val);
NXS_API const char* nxs_value_get_string(NxsValue val);
NXS_API int         nxs_value_get_bool  (NxsValue val);

/** Get type string: "number","string","bool","null","array","dict","function","instance","object" */
NXS_API const char* nxs_value_type(NxsValue val);

/** Release a value handle when no longer needed */
NXS_API void nxs_value_free(NxsValue val);

/* ── Preprocessor Defines ────────────────────────────────────────────── */

/** Set a #if define. value=1 means true, 0 means false. */
NXS_API void nxs_define(NxsVM vm, const char* name, int value);

/* ── Native Callbacks ────────────────────────────────────────────────── */

/**
 * Register a C function so scripts can call it by name.
 *
 * The callback receives a single string with all args space-separated,
 * and returns a string result ("42", "true", "hello", "null").
 *
 * Example:
 *   const char* my_sqrt(const char* args) {
 *       double n = atof(args);
 *       static char buf[32];
 *       snprintf(buf, 32, "%f", sqrt(n));
 *       return buf;
 *   }
 *   nxs_register_string_callback(vm, "sqrt", 1, my_sqrt);
 *   // script: sqrt(16) → "4.000000" → VNumber(4.0)
 */
typedef const char* (*NxsCallback)(const char* args);
NXS_API void nxs_register_string_callback(NxsVM vm, const char* name, int arity, NxsCallback callback);

/* ── Sandbox ─────────────────────────────────────────────────────────── */

/** Enable sandbox mode: blocks filesystem/network, limits instruction count */
NXS_API void nxs_enable_sandbox(NxsVM vm);

/* ── Error Handling ──────────────────────────────────────────────────── */

/** Get last error message. Returns "" if no error. */
NXS_API const char* nxs_get_error(NxsVM vm);

/** Clear the last error. */
NXS_API void nxs_clear_error(NxsVM vm);

/* ── Convenience macros ──────────────────────────────────────────────── */

/** Run a script and check for errors */
#define NXS_RUN_CHECK(vm, src, name) \
    do { \
        if (!nxs_run((vm), (src), (name))) { \
            fprintf(stderr, "[NxScript] Error in %s: %s\n", (name), nxs_get_error(vm)); \
            nxs_clear_error(vm); \
        } \
    } while(0)

#ifdef __cplusplus
}
#endif
#endif /* NXSCRIPT_H */
