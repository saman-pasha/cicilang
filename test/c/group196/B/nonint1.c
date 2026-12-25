// a function, a void call and other values where an integer constant or an integer is wanted (1.6.214)
void v(void); int fn(int); struct s { int a; }; int arr[2]; char str[3]; struct s st; int *ptr; double d;
enum e1 { A = fn }; enum e2 { B = 2.5, C = "a", D = arr, E = (fn) };
int a1[fn]; int a2[2.5]; int a3[arr]; int a4[v()];
struct b { int x : fn; int y : 2.5; int z : arr; };
int a5[2.5] = { 1, 2, 3 }; int a6 = sizeof(a5);
int h(int x) { int b[fn]; int c[v()]; switch (x) { case fn ... 3: return 1; case v(): return 2; } return b[0] + c[1]; }
int i(int x) { switch (x) { case fn: return 1; case str: return 2; case 2.5: return 3; case "a": return 4; case ptr: return 5; case st: return 6; case x: return 7; case fn(2): return 8; case &x: return 2; case (int) 2.5: return 3; case d: return 3; case 1.0f + 2: return 7; } return 0; }
int j(int x) { switch (st) { default: ; } switch (ptr) { default: ; } switch (d) { default: ; } switch (v()) { default: ; } switch (fn) { default: ; } switch ("a") { default: ; } return 1; }
int k(int x) { !v(); if (!v()) return 1; x = !v(); -v(); ~v(); v() && x; x || v(); if (v()) return 1; x = v() ? 1 : 2; x = v() + 1; x = (int) v(); return v() == 0; }
