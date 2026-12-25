// Android's C library dropped <sys/timeb.h>; JUCE includes it on Linux.
#pragma once
#include <sys/time.h>
struct timeb
{
    time_t time;
    unsigned short millitm;
    short timezone;
    short dstflag;
};
static inline int ftime(struct timeb *t)
{
    struct timeval tv;
    gettimeofday(&tv, 0);
    t->time = tv.tv_sec;
    t->millitm = (unsigned short)(tv.tv_usec / 1000);
    t->timezone = 0;
    t->dstflag = 0;
    return 0;
}
