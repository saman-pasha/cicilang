#pragma once
inline int hpos(int x) { const int &r = x > 0 ? x : throw 5; return r; }
struct Hd { int k; Hd(int i) : k(i) {} Hd(const Hd &o) : k(o.k + 100) {} ~Hd() { k = -1; } }; inline const Hd &hk(const Hd &h) { return h.k ? h : throw 6; }
