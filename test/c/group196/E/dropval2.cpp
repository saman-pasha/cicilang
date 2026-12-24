extern "C" int printf(const char *, ...);
struct R { int id; R(int i) : id(i) { printf("make %d\n", id); } R(const R &o) : id(o.id + 10) { printf("copy %d\n", id); } R(R &&o) noexcept : id(o.id + 100) { o.id = -1; printf("move %d\n", id); } ~R() { printf("dtor %d\n", id); } };
R get(int k) { return R(k); } void f(const R &r) { printf("f %d\n", r.id); } void g(R &&r) { printf("g %d\n", r.id); } void h(R r) { printf("h %d\n", r.id); }
int main() { f(static_cast<R>(get(1))); f((R)get(2)); f(R(get(3))); g(static_cast<R>(get(4))); h(static_cast<R>(get(5))); int k = static_cast<R>(get(6)).id; printf("%d\n", k); static_cast<R>(get(7)); (void)static_cast<R>(get(8)); R x = static_cast<R>(get(9)); const R &y = static_cast<R>(get(10)); printf("end\n"); }
