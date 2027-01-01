struct N { N(double) = delete; N(int, int) {} N(char *) {} };
struct T { template <class X> T(X) = delete; T(int, int) {} };
struct W { N a; int b; }; W ww = {1.5, 2};
void k() { W w = {1.5, 2}; N c[2] = {N(1, 2), 1.5}; }
