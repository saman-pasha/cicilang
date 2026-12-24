__attribute__((target_clones("avx2","default","avx2"))) int f1(void) {return 1;}
__attribute__((target_clones("nosuch","default"))) int f2(void) {return 1;}
__attribute__((target_clones("default,avx2"))) int f3(void) {return 1;}
__attribute__((target_clones("avx,default","avx2"))) int f4(void) {return 1;}
__attribute__((target_clones("adx","default"))) int f5(void) {return 1;}
__attribute__((target_clones("arch=nosuch","default"))) int f6(void) {return 1;}
__attribute__((target_clones("arch=haswell","default","sse4.2","avx"))) int f7(void) {return 1;}
__attribute__((target_clones("default"))) int f8(void) {return 1;}
__attribute__((target_clones("default","default"))) int f9(void) {return 1;}
__attribute__((target_clones("no-avx","default"))) int f10(void) {return 1;}
__attribute__((target_clones(""))) int f11(void) {return 1;}
__attribute__((target_clones)) int f12(void) {return 1;}
__attribute__((target_clones(1))) int f13(void) {return 1;}
__attribute__((target_clones("default"))) int f14;
__attribute__((target_clones("tune=haswell","default"))) int f15(void) {return 1;}
int main(void) { return f1() + f2() + f3() + f4() + f5() + f6() + f7() + f8() + f9() + f10(); }
