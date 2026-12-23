/* a macro whose body is an attribute's name and its argument alone: clang's error is at the attribute, with the macro's note, and the unit's later words are said */
#define B aligned(3)
#define AL _Alignas(6)
#define W(x) x
__attribute__((B)) int k; char c = 300;
AL int x;
struct s { __attribute__((B)) int k; int m; };
W(__attribute__((B)) int k2); char d = 301;
int z = 1/0;
