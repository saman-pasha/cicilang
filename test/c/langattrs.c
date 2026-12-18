/* AN ATTRIBUTE OF ANOTHER LANGUAGE, for the driver gate (1.6.167): CUDA's, OpenCL's and Objective-C's names and C++'s in C
   are clang's `'device' attribute ignored' wherever they stand -- a record's key, an enumerator, a block's object, a label, a
   function and its definition, a typedef, a parameter, a member and a bit-field --, the name as it is written */
struct __attribute__((device)) S1 { int a; };
enum E2 { A2 __attribute__((shared)) };
int f3(void) { __attribute__((host)) int x = 0; lab: __attribute__((global)) ; return x; }
__attribute__((device)) int f4(void) { return 0; }
int f5(void) __attribute__((coro_wrapper));
typedef int T6 __attribute__((managed));
union __attribute__((constant)) U7 { int a; };
__attribute__((launch_bounds(1, 2))) void f8(void);
__attribute__((__device__, unused)) static int v9;
int (*fp10)(void) __attribute__((nosvm));
void f11(__attribute__((objc_direct)) int p);
struct S12 { int m __attribute__((called_once)); int b : 3 __attribute__((cluster_dims)); };
__attribute__((require_constant_initialization)) int v14 = 1;
int main(void) { return v9 + f3() + f4(); }
