struct { int a; } __attribute__((deprecated)) v;
typedef struct __attribute__((deprecated)) { int a; } T;
  struct __attribute__((deprecated)) { int b; } w, *pw;
typedef struct { int a; } __attribute__((deprecated)) U;
enum __attribute__((deprecated)) { e1, e2 };
typedef enum __attribute__((deprecated)) { e3 } E;
int arr[e2 + 1];
union { int a; } __attribute__((deprecated("no"))) un;
int main(void) {
  T t = { 1 }; U u = { 2 }; E x = e3;
  struct { int c; } __attribute__((deprecated)) lo = { 1 };
  (void)sizeof(T);
  return v.a + w.b + t.a + u.a + e1 + e2 + x + arr[0] + un.a + lo.c + (pw != 0);
}
