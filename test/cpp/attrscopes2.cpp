// the shapes of which the walk said no word in C++ until 1.6.218 (1.6.169): another language's name with an empty list or before two
// declarators; a class that is final; a member function; `init_priority' on a block's extern object, which clang refuses by
// its scope
void n1(void) { __attribute__((counted_by())) long v; (void)v; }
struct N3 final { __attribute__((cold)) int m; };
struct N4 { __attribute__((stdcall)) void f(); };
__attribute__((btf_type_tag)) int n5, n6;   // another language's name before two declarators: clang's word once
extern long w7; void n7(void) { extern long w7 __attribute__((init_priority("s"))); (void)w7; }
int main() { return 0; }
