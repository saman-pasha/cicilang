struct N { void o(int) = delete; void o(long); void o(const char *); };
void b2(N &n) { n.o(1); }
