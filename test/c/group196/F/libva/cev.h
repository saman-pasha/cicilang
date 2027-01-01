#pragma once
struct CE { int v; consteval CE(int x) : v(x) {} static consteval int twice(int x) { return 2 * x; } consteval int get() const { return v; } };
