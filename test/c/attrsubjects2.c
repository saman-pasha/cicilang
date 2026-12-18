// clang's words of an attribute by its subject in a file whose macros write no attribute: the tokens are read as they
// stand, a list that names a macro has its body in place, and a declaration whose name is a macro tells no subject
#define NAME g2(void)
__attribute__((cold)) int NAME;
#define SN stdcall
__attribute__((SN)) void x1(void);
#define CN cold
__attribute__((CN)) int x2;
__attribute__((cold)) int x3;
__attribute__((fastcall)) void x4(void) { }
__attribute__((format(printf, 1, 2))) int x5;
__attribute__((zzqq)) int x6;
int main(void) { return x2 + x3 + x5 + x6; }
