/* the errors that a file's initializer has as a statement's: a call's count, an operator's operand, a value of no type of its object, a size of an incomplete type */
struct S { int a; int *b; };
struct I;
enum E { E0, E1 };
extern int gf(int a, int b); extern void vf(void);
extern const int ci; extern int arr[4];
int v1 = gf(1);
int v2 = gf(1, 2, 3);
int v3 = 1.5 % 2;
int v4 = ~1.5, v5 = ++5;
int v6 = ci = 3;
int v7 = E0 = 1;
int v8 = (arr = 0, 1);
int v9 = vf();
int v10 = vf() + 1;
int v11 = sizeof(struct I);
int v12 = &1;
int v13 = _Alignof(struct Nope);
