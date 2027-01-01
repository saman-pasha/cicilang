// A CLASS DEFINED IN A DECLARATION OF SEVERAL OBJECTS, WITH A DEFAULT MEMBER INITIALIZER (1.6.207): the check of a tag defined
// twice compared the two copies of its body, whose initializers are not one term, and refused the program
extern "C" int printf(const char *, ...);
struct In { int k = 4; int m() const { return k + 1; } } in, in2;
struct Pair { int a = 1, b = 2; } p, *q = &p, arr[2];
int main() {
  struct Loc { int v = 7; } x, y;
  in2.k = 9; y.v = 3;
  printf("%d %d %d %d %d %d %d %d\n", in.k, in2.k, in.m(), q->b, arr[1].a, x.v, y.v, in2.m());
  return 0;
}
