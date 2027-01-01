#pragma once
int f(void) __attribute__((foo));
#define ATTR __attribute__((bar))
int g(void) ATTR;
