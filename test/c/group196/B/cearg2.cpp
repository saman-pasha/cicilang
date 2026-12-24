/* ... of each kind of conversion (1.6.196) */
constexpr int f8(signed char c) { return c; }
constexpr int fu(unsigned char c) { return c; }
constexpr int fb(bool c) { return c; }
constexpr int fi(int c) { return c; }
constexpr int fs(short c) { return c; }
constexpr double fd(float c) { return c; }
constexpr int a1 = f8(2.5);
constexpr int a2 = f8(-200);
constexpr int a3 = fu(300);
constexpr int a4 = fu(-1);
constexpr int a5 = fb(2);
constexpr int a6 = fi(3000000000);
constexpr int a7 = fi(3000000000u);
constexpr int a8 = fs(40000);
constexpr int a9 = f8('\xff' + 256);
constexpr double b1 = fd(1e300);
constexpr int b2 = f8(200u);
constexpr int b3 = f8(1 ? 200 : 3);
constexpr int b4 = f8(1 << 7);
constexpr signed char b6 = 200;
constexpr int b7 = (signed char)200;
constexpr int b8 = f8(200L);
const int c1 = f8(2.5);
const int c2 = f8(-200);
const int c3 = fu(300);
const int c4 = fb(2);
const int c5 = fi(3000000000u);
