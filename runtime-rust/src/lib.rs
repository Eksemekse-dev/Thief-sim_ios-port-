use std::ffi::CStr;
use std::fs::{create_dir_all, OpenOptions};
use std::io::Write;
use std::os::raw::c_char;
use std::path::Path;
use std::time::{SystemTime, UNIX_EPOCH};

const MODE_AOT: i32 = 0;
const MODE_JIT: i32 = 1;

fn write_log(path: &str, level: &str, message: &str) -> i32 {
    let log_path = Path::new(path);
    if let Some(parent) = log_path.parent() {
        if create_dir_all(parent).is_err() { return -2; }
    }
    let timestamp = SystemTime::now().duration_since(UNIX_EPOCH)
        .map(|d| d.as_secs()).unwrap_or(0);
    match OpenOptions::new().create(true).append(true).open(log_path) {
        Ok(mut file) => {
            if writeln!(file, "{} [{}] [rust-runtime] {}", timestamp, level, message).is_ok() { 0 } else { -3 }
        }
        Err(_) => -4,
    }
}

#[no_mangle]
pub unsafe extern "C" fn ts_runtime_start(log_path: *const c_char, mode: i32) -> i32 {
    if log_path.is_null() { return -1; }
    let path = match CStr::from_ptr(log_path).to_str() { Ok(v) => v, Err(_) => return -1 };
    write_log(path, "INFO", "Runtime bootstrap requested");
    write_log(path, "INFO", &format!("Target architecture: {}", std::env::consts::ARCH));
    match mode {
        MODE_AOT => {
            write_log(path, "INFO", "Execution mode: AOT");
            write_log(path, "WARN", "AOT translator backend is a scaffold; no x86-64 translation is implemented yet.");
            0
        }
        MODE_JIT => {
            write_log(path, "WARN", "Execution mode: JIT requested");
            write_log(path, "ERROR", "JIT execution is unavailable in this iOS build; dynamic executable memory is restricted.");
            -10
        }
        _ => {
            write_log(path, "ERROR", "Unknown execution mode");
            -5
        }
    }
}

#[no_mangle]
pub unsafe extern "C" fn ts_runtime_log(log_path: *const c_char, level: i32, message: *const c_char) -> i32 {
    if log_path.is_null() || message.is_null() { return -1; }
    let path = match CStr::from_ptr(log_path).to_str() { Ok(v) => v, Err(_) => return -1 };
    let msg = match CStr::from_ptr(message).to_str() { Ok(v) => v, Err(_) => return -1 };
    let label = match level { 0 => "DEBUG", 1 => "INFO", 2 => "WARN", _ => "ERROR" };
    write_log(path, label, msg)
}
