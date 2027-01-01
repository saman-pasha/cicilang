#ifndef HDRIN1_H
#define HDRIN1_H
struct P { int a; };
static inline int get(const struct P *p) { return p->a; }
int missing(void);
static int notused(void) { return MISS; }
#pragma once
#endif
