// a value that a class's name makes fills an array's element whole: no braces are missing (1.6.214)
struct M { int v; M(int x) : v(x) {} };
struct Q { int a, b; };
struct H { M a[2]; int n; };
struct K { Q q[2]; int n; };
int f() {
  H h = {{M(1), M(2)}, 3};
  K k = {{Q{1, 2}, Q{3, 4}}, 3}; K k2 = {{1, 2, 3, 4}, 5}; K k3 = {1, 2, 3, 4, 5};
  return h.a[1].v + k.n + k2.n + k3.n;
}
