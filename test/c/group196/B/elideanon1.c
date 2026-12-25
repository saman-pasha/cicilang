typedef struct { int w, h; } im; typedef struct { int x, y; } pt; typedef struct { pt a, b; } seg; struct o { int k; pt p; }; struct p2 { pt p; int k; };
void c1(im i, pt org) { struct o o1 = { org }; }
void c2(im i, pt org) { struct o o1 = { 1, org }; struct p2 q = { org, 2 }; struct p2 r = { i, 2 }; }
void c3(im i, pt org) { pt ar[2] = { org, i }; int k[2] = { org, 1 }; int m = { org }; pt z = { i }; }
enum { FA = 1, FB }; int b1(int f) { if (FA == FA) return 1; if (FA == FB) return 2; if (f & FA == FA) return 5; return FA == 1; }
