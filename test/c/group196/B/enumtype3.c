int i; struct S { int a; } s;
enum E { A, G = s };
enum E1 { A1, G1 = sizeof s };
enum E2 { A2, G2 = A2 ? 1 : i };
int a["a"]; int b[s]; int c[1.5]; int d[&i];
struct B { int x : 1.5; int y : "a"; };
int f(int n) { switch (n) { case "a": return 1; case 1.5: return 2; } return 0; }
int i;
int g(int n) { switch (n) { case &i: return 3; } return 0; }
int h(void) { int e["b"]; return 0; }
