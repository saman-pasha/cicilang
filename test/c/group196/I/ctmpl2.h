#ifndef CTMPL2_H
#define CTMPL2_H
#include <optional.pl>
template <class T> struct keep { optional<T> o; int n = 0; void put(T &x) { o = clone(x); n++; } T &get() { return *o; } };
#endif
