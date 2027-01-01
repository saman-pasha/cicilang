struct S { int v; }; const S cm(); template <class T> T &&dv();
template <class U> int kd(U &&) { return 1; } template <class U> int kd(const U &&) { return 3; }
template <class U> int k2(U &&) { return 1; } template <class U> int k2(const U &) { return 4; } template <class U> int k3(const U &&) { return 1; } template <class U> int k3(const U &) { return 4; }
int main() { return kd(cm()) + kd(dv<const S>()) + k2(cm()) + k3(cm()); }
