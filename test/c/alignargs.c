/* alignargs.c: an alignment's argument that clang refuses, each in its words at the attribute's line, for the driver gate
   (1.6.174): not a power of 2, 0 and a negative value, past 2^32, a floating value, a string and an object's value; a const
   object's too, which C folds not; and the forms that clang takes beside them */
int x = 4;
const int k = 8;
enum E { P = 2, Q, R = Q * 2 + 1, S };
#define AL 6
#define SEC4 __attribute__((aligned(12)))
int a __attribute__((aligned(3))) = 1;
int b __attribute__((aligned(x))) = 2;
int c __attribute__((aligned(1.5))) = 3;
int d __attribute__((aligned(0))) = 4;
int e __attribute__((aligned(-4))) = 5;
int f __attribute__((aligned(1 << 30))) = 6;
struct S1 { int m __attribute__((aligned(6))); int n; };
_Alignas(3) int g = 7;
int h __attribute__((aligned)) = 8;
int j __attribute__((aligned("x"))) = 10;
typedef int T __attribute__((aligned(12)));
int kf(int p __attribute__((aligned(5)))) { return p; }
int l __attribute__((aligned(2 * 8))) = 11;
_Alignas(0) int m2 = 12;
_Alignas(5) int m3 = 13;
int q1 __attribute__((aligned(k))) = 14;
int q2 __attribute__((aligned(Q))) = 15;
int q3 __attribute__((aligned(R))) = 16;
int q4 __attribute__((aligned(S))) = 17;
int q5 __attribute__((aligned(P * 4))) = 18;
int q6 __attribute__((aligned(AL))) = 19;
int q7 SEC4 = 20;
int q8 __attribute__((__aligned__(1ULL << 33))) = 21;
int q9 __attribute__((aligned(sizeof(int) * 3))) = 22;
int q10 __attribute__((aligned((int)4.0))) = 23;
_Alignas(int) int q11 = 24;
struct __attribute__((aligned(3))) T1 { int m; };
int main(void) { int loc __attribute__((aligned(24))) = 1; int ok __attribute__((aligned(16))) = 2; return a + b + c + d + e + f + g + h + j + l + m2 + m3 + loc + ok + q1; }
