struct J { template <class T> static int h(T t) { return 1; } template <class T> int mem(T t) { return 2; } };
void a() { double (*p)(char *) = J::h; }
void b() { auto q = J::h; }
void c() { int (J::*m)(int, int) = &J::mem; }
void d() { int (*r)(int, int) = &J::h; }
void e() { J::h; }
int main() { return 0; }
