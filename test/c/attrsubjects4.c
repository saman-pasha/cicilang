// a calling convention by the machine: aarch64 has no regcall, x86-64 no aarch64_vector_pcs
__attribute__((regcall)) void r1(void);
__attribute__((aarch64_vector_pcs)) void r2(void);
__attribute__((stdcall)) void r3(void);
__attribute__((cold)) int r4;
