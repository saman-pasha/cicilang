int seen; void sf(int *p) { seen += *p; }
struct A { void (*cb)(int *); static void (*sb)(int *); void go(int *p) { cb(p); sb(p); this->sb(p); A::sb(p); (*sb)(p); } }; void (*A::sb)(int *) = sf;
int main() { A a{sf}; int k = 2; a.go(&k); a.sb(&k); A::sb(&k); return seen - 14; }
