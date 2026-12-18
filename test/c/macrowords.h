/* the program's own header of macrowords.c and of test/cpp/macrowords.cpp (1.6.167): each macro's body writes what clang
   says a word of where the macro is used, with its note at this header's line */
#define HBIG 9223372036854775808
#define HTWICE volatile volatile
#define HTINY 2e-400
#define HNOT(a, b) (!a == b)
#define HDIV(p) (sizeof p / sizeof *p)
#define HVAL 300
#define HCHAIN HVAL
