#ifndef CONCORD_H
#define CONCORD_H

#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Mirrors `ConcordIosOptions` in concord/bins/ios/src/abi.rs. A zero
/// field keeps the core's own value; `concord_start(NULL)` is all zero.
typedef struct ConcordIosOptions {
  uint32_t worker_threads;
  uint64_t memory_limit;
  uint64_t memory_safety_margin;
} ConcordIosOptions;

/// Starts the core, once per process. Returns 0 when the core runs,
/// -1 when it could not start.
int32_t concord_start(const ConcordIosOptions *options);

/// Serves Core sessions on the Unix socket at `path` to clients that
/// prove they hold `token` (32 lowercase hex digits, generated anew for
/// every tunnel start). Returns 0 once connections are accepted, or a
/// negative code: -1 core not running, -2 bad path/token, -3 path too
/// long for a Unix socket address, -4 already listening, -5 path holds
/// a non-socket file, -6 socket could not be created, -7 the core has
/// listened and stopped already (a core listens once).
int32_t concord_listen(const char *path, const char *token);

/// Stops what `concord_listen` started and removes the socket. The core
/// cannot listen again afterwards. Harmless when not listening.
void concord_listen_stop(void);

/// Links the Dart VM API (`NativeApi.initializeApiDLData`); 0 on
/// success. The Runner's Dart side calls this and `concord_open`
/// directly over FFI for the in-app Core.
int32_t concord_init_dart_api(const void *data);

/// Opens a session whose messages are posted to the Dart port
/// `port`. Returns the session, or 0 when the core is not up or the
/// Dart API was not initialised.
uint64_t concord_open(int64_t port);

/// A session's outgoing messages, handed over one at a time on a core
/// thread; the bytes are valid only during the call. Returning false
/// says the host is gone and ends the session.
typedef bool (*ConcordDeliver)(void *context, const uint8_t *data, size_t len);

/// Runs with the context once the core no longer holds the session, and
/// right away when `concord_open_callback` returns 0.
typedef void (*ConcordRelease)(void *context);

/// Opens a session whose messages go to `deliver` with `context`. The
/// callbacks must be safe to call from any thread with `context` until
/// `release` has run. Returns the session, or 0 when the core is not up.
uint64_t concord_open_callback(ConcordDeliver deliver, void *context,
                               ConcordRelease _Nullable release);

/// Copies one message onto a session. Returns 0 when the session does
/// not exist. A message longer than the core's message limit is not
/// copied; the session answers it with a `payload_too_large` error whose
/// id is null and goes on.
int32_t concord_send(uint64_t session, const uint8_t *data, size_t len);

/// Ends the session, cancelling everything it started. Closing twice is
/// harmless. `release` runs once the core has dropped the session, which
/// may be after this returns.
void concord_close(uint64_t session);

/// Hands a descriptor to the core, which closes it. The returned handle
/// is what `tun.start` names as {"kind":"inherited","handle":...};
/// 0 means the core is not up, and the descriptor is closed.
uint64_t concord_adopt_fd(int32_t fd);

/// The system's memory pressure: 0 none, 2 warning, 3 critical.
/// Does nothing before the core runs.
void concord_memory_pressure(int32_t level);

#ifdef __cplusplus
}
#endif

// utun control socket lookup, for finding the packet flow's descriptor.
#define CTLIOCGINFO 0xc0644e03UL
struct ctl_info {
  uint32_t ctl_id;
  char ctl_name[96];
};
struct sockaddr_ctl {
  uint8_t sc_len;
  uint8_t sc_family;
  uint16_t ss_sysaddr;
  uint32_t sc_id;
  uint32_t sc_unit;
  uint32_t sc_reserved[5];
};

#endif
