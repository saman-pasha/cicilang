/* what clang says at a template's definition alone: comparisons and logical operators of a constant answer, constants (1.6.196) */
int g(); struct S { int v; }; int arr[3]; enum E1 { A1 = 1 }; enum E2 { B1 = 1 }; 
template <class T> void f(T t, int k, unsigned u, bool b, int *p, char c, E1 e1, E2 e2, S s, unsigned char h) {
  if (u < 0) g();
  if (h == 400) g();
  if (h > 255) g();
  if (k == k) g();
  if (b > 2) g();
  if (k && 3) g();
  if (k || 4) g();
  if (arr) g();
  if (!k == 3) g();
  if (!k & 3) g();
  if (k = 3) g();
  if ((k == 3)) g();
  if (e1 == e2) g();
  if (k & 3 == 1) g();
  if (k & b && k | 2 && b) g();
}
template <class T> void cmp(T t) { if (t == 400) g(); if (t && 3) g(); }
template <class T> void self(T t) { if (self<T>) g(); }
void useb() { S s; self(1); cmp('c'); f(1, 2, 3u, true, arr, 'c', A1, B1, s, 1); }
template <class T> struct X { int m; T t; void h(int i, X *o) {
  if (i == i) g();
  if (m = 2) g();
  i = i;
  if (arr) g();
  "x" + i;
  3 / 0;
  i / 0;
  1 << 40;
} };
void usex() { X<int> x; x.h(2, &x); }
int main() { return 0; }
