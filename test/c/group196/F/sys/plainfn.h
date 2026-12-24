#pragma once
inline int plain3(int x) { return x * 3; }
template <class T> T plaint(T x) { return x * 3; }
struct Pl { int v; int get() const { return v; } };
