#ifndef LK_DEPINNER_H
#define LK_DEPINNER_H
#define LK_DEPMSG(m) __attribute__((__deprecated__(m)))
#ifdef __cplusplus
extern "C" {
#endif
int newfn(int);
LK_DEPMSG("use newfn instead")
int oldfn(int);
#ifdef __cplusplus
}
#endif
#endif
