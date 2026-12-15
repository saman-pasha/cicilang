// a reference bound to a member of a conditional of class values (1.6.152; [class.temporary]/6.1, [expr.cond]/7): one object
// that the taken arm makes, destroyed at the reference's scope's end; a conditional of two calls under a member is a temporary of
// its statement; and a member of a class prvalue is an xvalue, which an rvalue reference binds ([expr.ref]/6.2)
extern "C" int printf(const char *, ...);
struct Q { int v; Q(int x) : v(x) { printf("make %d\n", v); } ~Q() { printf("drop %d\n", v); } int get() const { return v; } };
Q lit(int x) { return Q(x); }
int main(int argc, char **) {
  bool c = argc > 0;
  {
    const int &s = (c ? Q(1) : Q(2)).v;
    printf("s %d\n", s);
    const int &t = (!c ? lit(3) : lit(4)).v;
    printf("t %d\n", t);
    int u = (c ? Q(5) : Q(6)).v + 1;
    printf("u %d\n", u);
    int w = (c ? lit(7) : lit(8)).v + (c ? lit(9) : lit(10)).get();
    printf("w %d\n", w);
    const int &x = (c ? lit(11) : Q(12)).v;
    int &&y = (c ? Q(13) : Q(14)).v;
    y += 1;
    printf("x %d y %d\n", x, y);
  }
  printf("end\n");
  return 0;
}
