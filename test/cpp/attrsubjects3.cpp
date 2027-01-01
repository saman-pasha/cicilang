// the shapes of which the walk tells no subject in C++: an object that parentheses initialize is no function
__attribute__((stdcall)) int n1(int(3));
__attribute__((stdcall)) int n2(3);
namespace ns { __attribute__((cold)) int n3; }
extern "C" { __attribute__((stdcall)) void n4(void); }
