_Pragma("GCC warning \"w1\"")
#define W _Pragma("GCC warning \"w2\"")
W
int main(void) { _Pragma("clang diagnostic push") return 0; }
