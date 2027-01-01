/* what a truth value is there, and the order of the conditionals of one statement (1.6.196) */
typedef _Bool B; typedef int *IP;
_Bool gb(void); int *gp(void);
int f(int k, B b, B *pb, int j, IP q, B c) {
  int arr[3] = {1}; int a = 0;
  a += k + (j, b) ? 1 : 2;
  a += k + (b = 1) ? 1 : 2;
  a += k + (j ? b : c) ? 1 : 2;
  a += k + b++ ? 1 : 2;
  a += k + (_Bool)j ? 1 : 2;
  a += k + *pb ? 1 : 2;
  a += k + arr ? 1 : 2;
  a += k + &k ? 1 : 2;
  a += k + ({ j; b; }) ? 1 : 2;
  a += k + gb() ? 1 : 2;
  a += k + gp() ? 1 : 2;
  a += k + q ? 1 : 2;
  a += k + -b ? 1 : 2;
  a += k + (b, j) ? 1 : 2;
  a += k + pb[1] ? 1 : 2;
  a += q - q ? 1 : 2;
  a += k + (q = 0) ? 1 : 2;
  a += k - (b, c) ? 1 : 2;
  a += k
     + b ? 1 : 2;
  a += k + b ? 1
     : k + c ? 2
     : 3;
  a += k + b ? k + c
         ? 5 : 6
     : 3;
  a += (k + b) + c ? 1 : 2;
  a += k + b * c ? 1 : 2;
  a += k * k + c ? 1 : 2;
  a += k & k && c ? 1 : 2;
  a += b & c ? 1 : 2;
  a += j & k ? 1 : 2;
  a += j & (k > 2) ? 1 : 2;
  return a;
}
