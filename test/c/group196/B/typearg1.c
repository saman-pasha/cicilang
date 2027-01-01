int foo(int); 
void g1(int *q, int k) { k = foo(int a); q = 1; }
void g2(int *q, int k) { k = foo(int); q = 1; }
void g3(int *q, int k) { k = foo(k)
  (void) q; q = 1; }
void g4(int *q, int k) { k = q[1] (void) q; q = 1; }
void g5(int *q, int k) { k = k
  (void) q; q = 1; }
void g6(int *q, int k) { foo(3)
  (void) q; q = 1; }
void g7(int *q, int k) { k = 3 (int) 4; q = 1; }
