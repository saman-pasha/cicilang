/* the same in C++ (1.6.196) */
int x = 2 & 3 == 3;
enum { E = 2 & 3 == 3 };
int arr[2 | 3 == 3];
struct S { int b : 1 | 1 == 1; };
int f(int k) { static int y = 2 & 3 == 3; int loc[2 | 3 == 3]; switch (k) { case 2 | 3 == 2: return 1; } enum { F = 2 & 3 == 3 }; return sizeof(loc) + y + F; }
static_assert(2 | 3 == 3, "");
