// a static member template's written argument that its parameter's type does not take
struct M { template <short N> static int s() { return N; } };
int b1() { return M::s<1.5f>(); }
