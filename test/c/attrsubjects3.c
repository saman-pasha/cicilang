// the shapes of which the walk tells no subject: no word of -Wignored-attributes by the subject is said
__attribute__((stdcall(1))) void n1(void);          // a calling convention with arguments: clang's error
__attribute__((cold)) int n2 = 1, n3;                // two declarators: clang's word of each
struct N4 { char c; } __attribute__((ms_struct)) n4; // after a record's body the list is the record's
__attribute__((cold)) long n5, *n6;
void n7(void) { __attribute__((cold)) int n8 = 0; (void)n8; }
void n9(void) __attribute__((stdcall)) { }          // a list after a definition's parameters: clang's word of GCC beside it
