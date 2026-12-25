// a copy-initialization that a deleted constructor would convert, and typeid with no <typeinfo> (1.6.214)
struct S { S(int) = delete; S(long); };
struct R { R(int) = delete; R(); };
S h = 3;
S ok = 3L;
R g(3);
R i = 3;
void f() {
  S a = 3;
  S k(3);
  S m = 4L;
}
S r() { return 3; }
int t() { return typeid(int) == typeid(long); }
int main() { return 0; }
