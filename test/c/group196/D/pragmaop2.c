#define STR(x) #x
#define MSG(x) _Pragma(STR(message(x)))
MSG("one")
MSG("two")
int main(void) { return 0; }
