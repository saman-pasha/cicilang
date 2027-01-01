#include <cstdio>
struct B { int x; }; struct A { int y; }; struct D : A, B { int z; };
D d; int arr[3] = {1, 2, 3}; const int ci = 4; long l = 7;
B &b = static_cast<B &>(d);
int (&ra)[3] = static_cast<int (&)[3]>(arr);
int &e = static_cast<int &>(arr[1]);
int &cc = const_cast<int &>(static_cast<const int &>(arr[2]));
int &&y = static_cast<int &&>(d.y);
char &ch = reinterpret_cast<char &>(l);
int &cs = (int &)arr[0];
int f() { static int &&s = static_cast<int &&>(arr[0]); return ++s; }
int main() { b.x = 3; ra[0] = 9; e = 8; cc = 7; y = 6; ch++; cs++; f(); f(); printf("%d %d %d %d %d %ld\n", d.x, arr[0], arr[1], arr[2], d.y, l); }
