enum E : signed char { a = 127, b = -129 };
enum F : unsigned { c = -1 };
enum G : short { d = 32767, e };
enum L : unsigned char { l1 = 255, l2, l3 };
enum P : int { p = 1.5 };
enum R : unsigned { r = 4294967295u, r2 };
void f() { enum W : signed char { w = 128 }; }
enum AA : char { az = 1000 };
enum BB : short { bz = 40000 };
enum CC : signed char { cz = 128 };
enum EE : signed char { ez = 300 };
enum FF : int { fz = 3000000000 };
enum GG : signed char { gz = -200 };
enum HH : signed char { hz = 100 + 28 };
enum II : signed char { iz = (130) };
enum JJ : signed char { jz = 0x80 };
enum KK : unsigned char { kz = 256 };
enum LL : int { lz = 0xffffffff };
enum NN : signed char { nz = 255u };
enum OO : signed char { oz = 128L };
enum PP : unsigned char { pz = -1, pz2 };
enum QQ : signed char { qz = 'a' * 2 };
enum RR : short { rz = 1 ? 40000 : 2 };
int main() { return 0; }
