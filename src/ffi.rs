// Copyright (c) 2026 Hoanqnguyen292. All rights reserved.
// Proprietary source-available license — see LICENSE in the repository root.

//! C ABI for the iOS app (and any other non-Java front end).
//!
//! Every operation returns a heap-allocated JSON string that the caller must
//! release with [`garana_free_string`]. Only `garana_version` returns a plain
//! version string instead of JSON. All panics are caught at the boundary and
//! surfaced as `{"ok":false,"code":"internal_error"}`.

use crate::image_processing;
use crate::{api, CORE_VERSION};
use base64::engine::general_purpose::STANDARD;
use base64::Engine as _;
use serde::Serialize;
use std::ffi::{c_char, CStr, CString};
use std::panic::{catch_unwind, AssertUnwindSafe};
use std::ptr;
use std::slice;

#[derive(Debug, Serialize)]
struct PrepareResponse {
    ok: bool,
    code: String,
    #[serde(skip_serializing_if = "Option::is_none")]
    image: Option<String>,
}

impl PrepareResponse {
    fn done(image: &[u8]) -> Self {
        Self {
            ok: true,
            code: "done".to_string(),
            image: Some(STANDARD.encode(image)),
        }
    }

    fn error(code: &str) -> Self {
        Self {
            ok: false,
            code: code.to_string(),
            image: None,
        }
    }

    fn to_json(&self) -> String {
        serde_json::to_string(self).unwrap_or_else(|_| error_json("internal_error"))
    }
}

fn error_json(code: &str) -> String {
    serde_json::json!({ "ok": false, "code": code }).to_string()
}

fn into_c_string(value: String) -> *mut c_char {
    CString::new(value)
        .unwrap_or_else(|_| CString::new(error_json("internal_error")).expect("no NUL"))
        .into_raw()
}

fn c_string(ptr: *const c_char) -> Result<String, &'static str> {
    if ptr.is_null() {
        return Err("invalid_argument");
    }
    let value = unsafe { CStr::from_ptr(ptr) };
    value
        .to_str()
        .map(str::to_string)
        .map_err(|_| "invalid_argument")
}

fn byte_slice<'a>(ptr: *const u8, len: usize) -> Result<&'a [u8], &'static str> {
    if len == 0 {
        return Ok(&[]);
    }
    if ptr.is_null() {
        return Err("invalid_argument");
    }
    Ok(unsafe { slice::from_raw_parts(ptr, len) })
}

fn prepare_image_result(input: *const u8, input_len: usize) -> String {
    let bytes = match byte_slice(input, input_len) {
        Ok(bytes) => bytes,
        Err(code) => return PrepareResponse::error(code).to_json(),
    };
    match image_processing::prepare_avatar(bytes) {
        Ok(prepared) => PrepareResponse::done(&prepared.bytes).to_json(),
        Err(error) => PrepareResponse::error(error.code()).to_json(),
    }
}

/// Decodes, auto-rotates, centre-crops and resizes an image to the 512x512
/// avatar format Garena accepts. Returns `{"ok":true,"code":"done","image":"<base64>"}`
/// on success or `{"ok":false,"code":"..."}` on failure.
///
/// # Safety
/// `input` must point to `input_len` readable bytes (or be null when
/// `input_len` is zero). Free the returned string with [`garana_free_string`].
#[no_mangle]
pub unsafe extern "C" fn garana_prepare_image(input: *const u8, input_len: usize) -> *mut c_char {
    let outcome = catch_unwind(AssertUnwindSafe(|| prepare_image_result(input, input_len)));
    into_c_string(outcome.unwrap_or_else(|_| PrepareResponse::error("internal_error").to_json()))
}

/// Starts a login + avatar-change attempt and returns the same JSON shape as
/// Android's `ChangeResponse`:
/// `{"ok":true,"code":"done"}`, an error `{"ok":false,"code":"..."}`, or a
/// captcha challenge with `handle` and base64 `captcha_image`.
///
/// # Safety
/// String arguments must be valid NUL-terminated UTF-8; `image` must point to
/// `image_len` readable bytes. Free the returned string with [`garana_free_string`].
#[no_mangle]
pub unsafe extern "C" fn garana_change_avatar(
    account: *const c_char,
    password: *const c_char,
    image: *const u8,
    image_len: usize,
    model: *const c_char,
) -> *mut c_char {
    let outcome = catch_unwind(AssertUnwindSafe(|| -> Result<String, &'static str> {
        let account = c_string(account)?;
        let password = c_string(password)?;
        let image = byte_slice(image, image_len)?;
        let model = c_string(model)?;
        Ok(api::change_avatar(&account, &password, image, &model).to_json())
    }));
    match outcome {
        Ok(Ok(json)) => into_c_string(json),
        Ok(Err(code)) => into_c_string(error_json(code)),
        Err(_) => into_c_string(error_json("internal_error")),
    }
}

/// Resumes a session that is waiting for Garena's captcha answer and returns
/// JSON in the same shape as [`garana_change_avatar`].
///
/// # Safety
/// `answer` must be a valid NUL-terminated UTF-8 string. Free the returned
/// string with [`garana_free_string`].
#[no_mangle]
pub unsafe extern "C" fn garana_continue_captcha(
    handle: u64,
    answer: *const c_char,
) -> *mut c_char {
    let outcome = catch_unwind(AssertUnwindSafe(|| -> Result<String, &'static str> {
        let answer = c_string(answer)?;
        Ok(api::continue_captcha(handle, &answer).to_json())
    }));
    match outcome {
        Ok(Ok(json)) => into_c_string(json),
        Ok(Err(code)) => into_c_string(error_json(code)),
        Err(_) => into_c_string(error_json("internal_error")),
    }
}

/// Drops a pending captcha session and closes its Garena connection.
#[no_mangle]
pub extern "C" fn garana_cancel(handle: u64) {
    let _ = catch_unwind(AssertUnwindSafe(|| api::cancel(handle)));
}

/// Returns the current progress stage: 0 idle, 1 signing in, 2 signing
/// packets, 3 uploading image, 4 done.
#[no_mangle]
pub extern "C" fn garana_progress() -> i32 {
    catch_unwind(crate::progress_stage).unwrap_or(0)
}

/// Returns the Rust core version as a newly allocated C string. Free it with
/// [`garana_free_string`].
#[no_mangle]
pub extern "C" fn garana_version() -> *mut c_char {
    let outcome = catch_unwind(|| CORE_VERSION.to_string());
    into_c_string(outcome.unwrap_or_else(|_| "unknown".to_string()))
}

/// Releases a string previously returned by this library.
///
/// # Safety
/// `ptr` must be null or a pointer returned by a `garana_*` function that has
/// not already been freed.
#[no_mangle]
pub unsafe extern "C" fn garana_free_string(ptr: *mut c_char) {
    if !ptr.is_null() {
        drop(CString::from_raw(ptr));
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn take(ptr: *mut c_char) -> String {
        assert!(!ptr.is_null());
        let value = unsafe { CStr::from_ptr(ptr) }
            .to_str()
            .expect("utf-8")
            .to_string();
        unsafe { garana_free_string(ptr) };
        value
    }

    fn c(value: &str) -> CString {
        CString::new(value).unwrap()
    }

    #[test]
    fn prepare_image_returns_base64_payload() {
        let input = include_bytes!("../tests/fixtures/photo_800x600.jpg");
        let json = take(unsafe { garana_prepare_image(input.as_ptr(), input.len()) });
        let value: serde_json::Value = serde_json::from_str(&json).unwrap();
        assert_eq!(value["ok"], true);
        assert_eq!(value["code"], "done");
        let bytes = STANDARD
            .decode(value["image"].as_str().unwrap())
            .expect("base64");
        let decoded = image::load_from_memory(&bytes).unwrap();
        assert_eq!((decoded.width(), decoded.height()), (512, 512));
    }

    #[test]
    fn prepare_image_reports_bad_input() {
        let garbage = b"not an image";
        let json = take(unsafe { garana_prepare_image(garbage.as_ptr(), garbage.len()) });
        let value: serde_json::Value = serde_json::from_str(&json).unwrap();
        assert_eq!(value["ok"], false);
        assert_eq!(value["code"], "unsupported_format");

        let json = take(unsafe { garana_prepare_image(ptr::null(), 10) });
        let value: serde_json::Value = serde_json::from_str(&json).unwrap();
        assert_eq!(value["code"], "invalid_argument");
    }

    #[test]
    fn change_avatar_rejects_missing_fields_without_network() {
        let json = take(unsafe {
            garana_change_avatar(
                c("user").as_ptr(),
                c("").as_ptr(),
                b"image".as_ptr(),
                5,
                c("iPhone").as_ptr(),
            )
        });
        let value: serde_json::Value = serde_json::from_str(&json).unwrap();
        assert_eq!(value["ok"], false);
        assert_eq!(value["code"], "invalid_argument");

        let json = take(unsafe {
            garana_change_avatar(
                ptr::null(),
                c("pass").as_ptr(),
                b"image".as_ptr(),
                5,
                c("iPhone").as_ptr(),
            )
        });
        let value: serde_json::Value = serde_json::from_str(&json).unwrap();
        assert_eq!(value["code"], "invalid_argument");
    }

    #[test]
    fn continue_captcha_unknown_handle_and_version_are_stable() {
        let json = take(unsafe { garana_continue_captcha(987_654_321, c("abcd").as_ptr()) });
        let value: serde_json::Value = serde_json::from_str(&json).unwrap();
        assert_eq!(value["code"], "invalid_state");

        let version = take(garana_version());
        assert_eq!(version, CORE_VERSION);
        assert_eq!(garana_progress(), 0);

        unsafe {
            garana_cancel(987_654_321);
            garana_free_string(ptr::null_mut());
        }
    }
}
