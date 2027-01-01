int arr[3] = { 1.5, 2.5 };
char ch[2] = { 300, 301 };
int two[2][2] = { { 1.5, 2 }, { 3, 4.5 } };
struct S { int a[2]; int b; } s = { { 1.5, 2.5 }, 3.5 };
float f[2] = { 16777217, 1 };
int one = 1.5;
int main(void) { static int st[2] = { 5.5, 6.5 }; int l[2] = { 7.5, 8.5 }; return st[0] + l[0]; }
