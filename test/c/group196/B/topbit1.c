int f(signed char); int g(int);
int main(void) {
  signed char a = 255; signed char b = 0377; signed char c = 0xff; signed char d = 0x80; signed char e = 0b11111111; signed char h = 0xffu;
  int i = 4294967295u; int j = 037777777777; int k = 0xffffffffu; int l = 3000000000u; int m = ~0u; int n = 0x80000000 + 0;
  short o = 0xffff; short p = 65535; char q = 0xe9; char r = 233; int s = -1u; int t = (unsigned)-1;
  f(0xff); f(255); g(0x80000000); a = 0xff; i = 0xffffffff; char arr[3] = { 0xef, 0xbb, 191 };
  return a + b + c + d + e + h + i + j + k + l + m + n + o + p + q + r + s + t + arr[0];
}
