// Force-included into JUCE and surge-common on Android, which are built through
// their desktop Linux paths. These are the functions Android's C library lacks.
#pragma once
#include <errno.h>
#include <execinfo.h>
#include <pthread.h>

// JUCE only cancels a stuck thread, which the Surge modules never do.
static inline int pthread_cancel(pthread_t) { return ENOSYS; }

// Debug stack dumps. Android has these from API 33.
#if __ANDROID_API__ < 33
static inline int backtrace(void **, int) { return 0; }
static inline char **backtrace_symbols(void *const *, int) { return nullptr; }
#endif
