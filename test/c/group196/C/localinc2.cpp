struct Q;
void f() {
  struct L;
  struct M {
    L l;
  };
  struct N {
    Q q[2];
  };
  union U {
    int i;
    Q q;
  };
}
struct Z { friend struct Y; };
struct X {
  struct Y y;
};
int main() {}
