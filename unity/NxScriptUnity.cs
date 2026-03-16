/**
 * NxScriptUnity.cs — Unity binding for NxScript
 *
 * P/Invokes the C API from libNxScript (built from bindings/c/).
 *
 * Setup:
 *   1. Build the C library:  haxe bindings/c/c_binding.hxml
 *   2. Copy NxScript.dll (Windows) or libNxScript.so (Linux/Mac) to
 *      your Unity project's Assets/Plugins/ folder
 *   3. Copy this file to Assets/Scripts/
 *
 * Usage:
 *   using NxScript;
 *
 *   void Start() {
 *       vm = new NxVM();
 *       vm.RunScript(@"
 *           static var score = 0
 *           func addScore(n) { score = score + n }
 *       ", "game.nx");
 *   }
 *
 *   void Update() {
 *       vm.SetNumber("delta", Time.deltaTime);
 *       vm.Call("update");
 *   }
 */

using System;
using System.Runtime.InteropServices;
using UnityEngine;

namespace NxScript {

    public class NxVM : IDisposable {

        #if UNITY_EDITOR_WIN || UNITY_STANDALONE_WIN
        const string LIB = "NxScript";
        #elif UNITY_EDITOR_OSX || UNITY_STANDALONE_OSX
        const string LIB = "libNxScript";
        #else
        const string LIB = "libNxScript";
        #endif

        [DllImport(LIB)] static extern int    nxs_create();
        [DllImport(LIB)] static extern void   nxs_free(int vm);
        [DllImport(LIB)] static extern void   nxs_reset(int vm);
        [DllImport(LIB)] static extern int    nxs_run(int vm, string source, string name);
        [DllImport(LIB)] static extern int    nxs_run_file(int vm, string path);
        [DllImport(LIB)] static extern void   nxs_set_number(int vm, string name, double value);
        [DllImport(LIB)] static extern void   nxs_set_string(int vm, string name, string value);
        [DllImport(LIB)] static extern void   nxs_set_bool  (int vm, string name, int value);
        [DllImport(LIB)] static extern void   nxs_set_null  (int vm, string name);
        [DllImport(LIB)] static extern double nxs_get_number(int vm, string name);
        [DllImport(LIB)] static extern IntPtr nxs_get_string(int vm, string name);
        [DllImport(LIB)] static extern int    nxs_get_bool  (int vm, string name);
        [DllImport(LIB)] static extern int    nxs_call0(int vm, string fn);
        [DllImport(LIB)] static extern int    nxs_call1(int vm, string fn, int a0);
        [DllImport(LIB)] static extern int    nxs_call2(int vm, string fn, int a0, int a1);
        [DllImport(LIB)] static extern int    nxs_call3(int vm, string fn, int a0, int a1, int a2);
        [DllImport(LIB)] static extern int    nxs_value_number(double n);
        [DllImport(LIB)] static extern int    nxs_value_string(string s);
        [DllImport(LIB)] static extern int    nxs_value_bool(int b);
        [DllImport(LIB)] static extern int    nxs_value_null();
        [DllImport(LIB)] static extern double nxs_value_get_number(int val);
        [DllImport(LIB)] static extern IntPtr nxs_value_get_string(int val);
        [DllImport(LIB)] static extern int    nxs_value_get_bool(int val);
        [DllImport(LIB)] static extern void   nxs_value_free(int val);
        [DllImport(LIB)] static extern void   nxs_define(int vm, string name, int value);
        [DllImport(LIB)] static extern void   nxs_enable_sandbox(int vm);
        [DllImport(LIB)] static extern IntPtr nxs_get_error(int vm);
        [DllImport(LIB)] static extern void   nxs_clear_error(int vm);


        int vmId;
        bool disposed = false;

        public NxVM() {
            vmId = nxs_create();
        }

        public void Dispose() {
            if (!disposed) {
                nxs_free(vmId);
                disposed = true;
            }
        }


        public bool RunScript(string source, string name = "script") {
            bool ok = nxs_run(vmId, source, name) != 0;
            if (!ok) Debug.LogError($"[NxScript] Error in {name}: {GetError()}");
            return ok;
        }

        public bool RunFile(string path) {
            bool ok = nxs_run_file(vmId, path) != 0;
            if (!ok) Debug.LogError($"[NxScript] Error loading {path}: {GetError()}");
            return ok;
        }

        public void Reset() => nxs_reset(vmId);


        public void   SetNumber(string name, double v) => nxs_set_number(vmId, name, v);
        public void   SetFloat (string name, float v)  => nxs_set_number(vmId, name, v);
        public void   SetString(string name, string v) => nxs_set_string(vmId, name, v);
        public void   SetBool  (string name, bool v)   => nxs_set_bool  (vmId, name, v ? 1 : 0);
        public void   SetNull  (string name)            => nxs_set_null  (vmId, name);

        public double GetNumber(string name) => nxs_get_number(vmId, name);
        public float  GetFloat (string name) => (float)nxs_get_number(vmId, name);
        public string GetString(string name) => Marshal.PtrToStringAnsi(nxs_get_string(vmId, name));
        public bool   GetBool  (string name) => nxs_get_bool(vmId, name) != 0;


        /// Call a script function with no args. Returns the numeric result.
        public double Call(string fn) {
            int r = nxs_call0(vmId, fn);
            double v = nxs_value_get_number(r);
            nxs_value_free(r);
            return v;
        }

        /// Call with one float argument.
        public double Call(string fn, float a0) {
            int va0 = nxs_value_number(a0);
            int r   = nxs_call1(vmId, fn, va0);
            double v = nxs_value_get_number(r);
            nxs_value_free(va0); nxs_value_free(r);
            return v;
        }

        /// Call with two float arguments.
        public double Call(string fn, float a0, float a1) {
            int va0 = nxs_value_number(a0);
            int va1 = nxs_value_number(a1);
            int r   = nxs_call2(vmId, fn, va0, va1);
            double v = nxs_value_get_number(r);
            nxs_value_free(va0); nxs_value_free(va1); nxs_value_free(r);
            return v;
        }

        /// Call with a string argument, returns string.
        public string CallString(string fn, string a0) {
            int va0 = nxs_value_string(a0);
            int r   = nxs_call1(vmId, fn, va0);
            string v = Marshal.PtrToStringAnsi(nxs_value_get_string(r));
            nxs_value_free(va0); nxs_value_free(r);
            return v;
        }


        public void Define(string name, bool value = true) => nxs_define(vmId, name, value ? 1 : 0);


        public void EnableSandbox() => nxs_enable_sandbox(vmId);


        public string GetError() => Marshal.PtrToStringAnsi(nxs_get_error(vmId)) ?? "";
        public void   ClearError() => nxs_clear_error(vmId);
    }

    /// MonoBehaviour helper — manages VM lifecycle with the GameObject
    public class NxScriptComponent : MonoBehaviour {
        public NxVM vm { get; private set; }

        [Tooltip("Script file to load on Start (relative to StreamingAssets)")]
        public string scriptFile = "";

        void Awake()   { vm = new NxVM(); }
        void OnDestroy() { vm?.Dispose(); }

        void Start() {
            if (!string.IsNullOrEmpty(scriptFile)) {
                string path = System.IO.Path.Combine(Application.streamingAssetsPath, scriptFile);
                vm.RunFile(path);
            }
        }

        void Update() {
            vm.SetFloat("delta", Time.deltaTime);
            vm.SetFloat("time",  Time.time);
        }
    }
}
