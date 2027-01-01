/* a loop's pragmas and the floating ones in a body */
void f0(void) {
#pragma clang loop unroll(enable)
for(;;);}
void f1(void) {
#pragma clang loop unroll(foo) vectorize(enable)
for(;;);}
void f2(void) {
#pragma clang loop vectorize(foo)
for(;;);}
void f3(void) {
#pragma clang loop vectorize()
for(;;);}
void f4(void) {
#pragma clang loop vectorize(3)
for(;;);}
void f5(void) {
#pragma clang loop interleave(assume_safety)
for(;;);}
void f6(void) {
#pragma clang loop distribute(full)
for(;;);}
void f7(void) {
#pragma clang loop pipeline(enable)
for(;;);}
void f8(void) {
#pragma clang loop pipeline(foo)
for(;;);}
void f9(void) {
#pragma clang loop vectorize_predicate(foo)
for(;;);}
void f10(void) {
#pragma clang loop unroll_count(0)
for(;;);}
void f11(void) {
#pragma clang loop unroll_count(-1)
for(;;);}
void f12(void) {
#pragma clang loop unroll_count()
for(;;);}
void f13(void) {
#pragma clang loop unroll_count(2) x
for(;;);}
void f14(void) {
#pragma clang loop vectorize_width(4, scalable)
for(;;);}
void f15(void) {
#pragma clang loop vectorize_width(4, foo)
for(;;);}
void f16(void) {
#pragma clang loop vectorize_width(scalable)
for(;;);}
void f17(void) {
#pragma clang loop unroll(enable)
int x;}
void f18(void) {
#pragma clang loop unroll(enable)
}
void f19(void) {
#pragma clang loop unroll(enable)
;}
void f20(void) {
#pragma clang loop unroll(enable) unroll(full)
for(;;);}
void f21(void) {
#pragma clang loop unroll(disable) unroll_count(4)
for(;;);}
void f22(void) {
#pragma clang loop unroll_count(4) unroll(disable)
for(;;);}
void f23(void) {
#pragma clang loop unroll_count(4) unroll(full)
for(;;);}
void f24(void) {
#pragma clang loop vectorize(disable) vectorize_width(4)
for(;;);}
void f25(void) {
#pragma clang loop vectorize(enable) vectorize(enable)
for(;;);}
void f26(void) {
#pragma clang loop unroll(enable)
#pragma clang loop unroll(disable)
for(;;);}
void f27(void) {
#pragma unroll
int x;}
void f28(void) {
#pragma unroll(0)
for(;;);}
void f29(void) {
#pragma unroll 4
for(;;);}
void f30(void) {
#pragma unroll()
for(;;);}
void f31(void) {
#pragma unroll(4) x
for(;;);}
void f32(void) {
#pragma nounroll
int x;}
void f33(void) {
#pragma nounroll x
for(;;);}
void f34(void) {
#pragma nounroll
for(;;);}
void f35(void) {
#pragma unroll
#pragma nounroll
for(;;);}
void f36(void) {
#pragma GCC unroll
for(;;);}
void f37(void) {
#pragma GCC unroll 4
for(;;);}
void f38(void) {
#pragma GCC unroll 4 x
for(;;);}
void f39(void) {
#pragma GCC unroll 4
int x;}
void f40(void) {
#pragma GCC nounroll
for(;;);}
void f41(void) {
#pragma unroll_and_jam
for(;;);}
void f42(void) {
#pragma unroll_and_jam(4)
for(;;);}
void f43(void) {
#pragma unroll_and_jam(4)
int x;}
void f44(void) {
#pragma nounroll_and_jam
for(;;);}
void f45(void) {if (1)
#pragma unroll
for(;;);}
void f46(void) {
#pragma unroll
{for(;;);}}
void f47(void) {
int x;
#pragma STDC FENV_ACCESS OFF
}
void f48(void) {
#pragma STDC FENV_ACCESS OFF
}
void f49(void) {
int x;
#pragma STDC FP_CONTRACT OFF
}
void f50(void) {
#pragma STDC FP_CONTRACT OFF
}
void f51(void) {
int x;
#pragma STDC CX_LIMITED_RANGE ON
}
void f52(void) {
int x;
#pragma clang fp contract(off)
}
void f53(void) {
#pragma clang fp contract(off)
}
void f54(void) {
#pragma clang fp contract(off) reassociate(on)
}
void f55(void) {
#pragma clang fp contract()
}
void f56(void) {
#pragma clang fp eval_method(double)
}
void f57(void) {
#pragma clang fp reciprocal(foo)
}
void f58(void) {
#pragma float_control(push)
}
void f59(void) { int x;
#pragma clang optimize off
}
void f60(void) { 
#pragma ms_struct foo
}
void f61(void) { 
#pragma redefine_extname a
}
void f62(void) { 
#pragma clang section text="x"
}
void f63(void) {
#pragma STDC FP_CONTRACT ON x
}
void f64(void) {int x;
#pragma float_control(precise, on)
}
void f65(void) {
#pragma float_control(precise, on)
}
void f66(void) {
#pragma clang loop unroll(enable) vectorize(enable)
int x;}
void f67(void) {
#pragma clang loop unroll(enable) vectorize(enable) unroll_count(4)
for(;;);}
void f68(void) {
#pragma unroll(4)
#pragma unroll
for(;;);}
void f69(void) {
#pragma nounroll
#pragma clang loop unroll_count(4)
for(;;);}
void f70(void) {
#pragma unroll
#pragma clang loop unroll_count(4)
for(;;);}
void f71(void) {
#pragma GCC unroll 4
#pragma clang loop unroll_count(4)
for(;;);}
void f72(void) {
#pragma GCC unroll 4
#pragma unroll
#pragma clang loop vectorize_width(3) interleave_count(3) vectorize(enable) interleave(disable)
for(;;);}
void f73(void) {
#pragma clang loop vectorize_width(3) vectorize_width(4)
for(;;);}
void f74(void) {
#pragma clang loop vectorize_width(scalable) vectorize_width(4)
for(;;);}
void f75(void) {
#pragma clang loop pipeline(disable) pipeline_initiation_interval(4)
for(;;);}
void f76(void) {
#pragma clang loop distribute(enable) distribute(disable)
for(;;);}
void f77(void) {
#pragma nounroll_and_jam
int x;}
void f78(void) {
#pragma unroll_and_jam
#pragma nounroll_and_jam
for(;;);}
void f79(void) {
#pragma unroll_and_jam(3)
#pragma nounroll_and_jam
for(;;);}
void f80(void) {
#pragma clang loop vectorize_predicate(enable) vectorize(disable)
for(;;);}
void f81(void) {
#pragma clang loop unroll(enable)
if (1) for(;;); }
int main(void) { return 0; }
