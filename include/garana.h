/*
 * Copyright (c) 2026 Hoanqnguyen292. All rights reserved.
 * Proprietary source-available license — see LICENSE in the repository root.
 *
 * Garana Avatar Changer - C interface to the Rust core (iOS / non-Java hosts).
 *
 * All operation functions return a heap-allocated UTF-8 JSON string. Release
 * every returned string with garana_free_string(). Only garana_version()
 * returns a plain version string (also freed with garana_free_string()).
 */
#ifndef GARANA_H
#define GARANA_H

#include <stddef.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

/*
 * Decode, auto-rotate, centre-crop and resize an image to the 512x512 avatar
 * Garena accepts.
 *
 * Returns {"ok":true,"code":"done","image":"<base64>"} on success, or
 * {"ok":false,"code":"unsupported_format"|"invalid_image"|"image_too_large"|
 * "invalid_argument"|"internal_error"} on failure.
 */
char *garana_prepare_image(const uint8_t *input, size_t input_len);

/*
 * Start login + avatar change. Returns the shared ChangeResponse JSON:
 *   {"ok":true,"code":"done"}
 *   {"ok":false,"code":"<error code>"}
 *   {"ok":false,"code":"captcha_required","handle":<u64>,"captcha_image":"<base64>"}
 */
char *garana_change_avatar(const char *account,
                           const char *password,
                           const uint8_t *image,
                           size_t image_len,
                           const char *model);

/*
 * Resume a captcha challenge previously returned by garana_change_avatar or
 * garana_continue_captcha. Returns JSON in the same shape.
 */
char *garana_continue_captcha(uint64_t handle, const char *answer);

/* Drop a pending captcha session and close its Garena connection. */
void garana_cancel(uint64_t handle);

/* Current progress stage: 0 idle, 1 signing in, 2 signing packets, 3 uploading
 * image, 4 done. Poll while an operation is running. */
int32_t garana_progress(void);

/* Return the Rust core version as a newly allocated string. */
char *garana_version(void);

/* Free any string returned by this library. Passing NULL is safe. */
void garana_free_string(char *ptr);

#ifdef __cplusplus
}
#endif

#endif /* GARANA_H */
