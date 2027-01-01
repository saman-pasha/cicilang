struct A2 { int x, y; };
int f(A2 p) { auto [q1, q2] = A2{}; auto &[r1, r2] = p;
 return 0; }
