// clang's errors of an attribute's arguments (1.6.169): the count, a string that is none, an integer constant -- of a file's
// object and of a function, the name as it is written, a string's error at the argument and before the declaration's other
// words, a type attribute's before a declaration attribute's
#define ALIAS __attribute__((alias))
#define SEC(x) __attribute__((section(x)))
#define ARGS (1)
#define NR(x) __attribute__((noreturn(x)))
#define ID(x) x
__attribute__((noreturn(1))) void a1(void);
__attribute__((alias)) void a2(void);
__attribute__((alias("a", "b"))) int a3;
__attribute__((section(1))) int a4;
__attribute__((format(1, 2))) void a5(const char *, ...);
__attribute__((aligned(1, 2))) int a6;
__attribute__((deprecated(1))) int a7;
__attribute__((deprecated("a", "b", "c"))) int a8;
__attribute__((visibility)) int a9;
__attribute__((visibility(1))) int a10;
ALIAS void a11(void);
SEC(2) int a12;
__attribute__((__noreturn__(1))) void a13(void);
int a14 __attribute__((section(3)));
static int a15(void) __attribute__((alias(4)));
__attribute__((target_version(1))) void a16(void);
__attribute__((warn_unused_result(1))) void a17(void);
__attribute__((address_space(1, 2))) int a18;
__attribute__((packed(1))) int a19;
__attribute__((noreturn ARGS)) void a20(void);
NR(1) void a21(void);
ID(__attribute__((noreturn(1)))) void a22(void);
__attribute__((section(ID(1)))) int a23;
__attribute__((noreturn(0x10, 2u))) void a24(void);
__attribute__((noreturn("a" "b"))) void a25(void);
__attribute__((noreturn(1L))) void a26(void);
__attribute__((section("a" "b", "c"))) int a27 = 1;
__attribute__((cold, section(1), noinline)) int a28;
__attribute__((cold)) int a29 __attribute__((section(1)));
__attribute__((noinline, alias)) int a30 __attribute__((section(1), cold));
__attribute__((cold, address_space)) int a31;
__attribute__((cold, btf_type_tag)) int a32;
__attribute__((__const__)) int a33;
__attribute__((__const)) int a34;
__attribute__((__pure__)) int a35;
static __attribute__((__const)) long a36;
__attribute__((cleanup)) int a37;
void (*a38)(void) __attribute__((section(2)));
struct { int m; } a39 __attribute__((section(3)));
int (a40) __attribute__((alias(5), section(6)));
int main(void) { return 0; }
