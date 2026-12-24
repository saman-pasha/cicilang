/* line comments that a backslash continues, and the builtins of an outer frame (1.6.214; -Wcomment, -Wframe-address) */
// one \
 two
int a; // three \
 four \
 five
#define X 1 // six \
 seven
int b; /* x // y \
 */ int c; // plain
const char *s = "a // b \
c";
void *f(void) { __builtin_return_address(1); return __builtin_frame_address(2); }
int main(void) { return X - 1; }
