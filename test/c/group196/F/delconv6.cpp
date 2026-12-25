struct N { N(double) = delete; N(int, int) {} N(char *) {} };
struct T { template <class X> T(X) = delete; T(int, int) {} };
struct M { N n; M() : n(1.5) {} M(int) : n(2, 3) {} };
struct V { N n = 1.5; N m{2.5}; };
