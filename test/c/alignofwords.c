int x;
int h = _Alignof(x);
int arr[_Alignof(x)];
enum { EA = _Alignof(x) };
struct sa { int w : _Alignof(x); };
_Static_assert(_Alignof(x) == 4, "");
int f(int v) {
  switch (v) { case _Alignof(x): return 1; }
  static int a[_Alignof(x)];
  static int s = _Alignof(x);
  int b[_Alignof(x)];
  int c = _Alignof(x);
  return a[0] + s + b[0] + c;
}
