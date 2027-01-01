/* AN ESCAPE PAST ITS LITERAL'S ELEMENT (1.6.182): clang's errors `hex escape sequence out of range' and `octal escape sequence
   out of range', by the literal's kind -- eight bits a plain and a u8 one's, sixteen a u one's, thirty-two a U and an L one's;
   the escapes at each kind's last value say nothing, nor a literal in a macro's arguments, which the macro pastes into a
   wide one */
char a[] = "\x1234";
char b[] = "\777";
int c = '\x1234';
int d = u'\x10000';
int e = U'\x100000000';
int f = L'\x100000000';
unsigned short g[] = u"\x10000";
char h[] = "\xff\377";
int i = u'\xffff' + U'\xffffffff' + L'\xffffffff' + '\377';
unsigned short j[] = u"\xffff\177777";
int k[] = L"\xffffffff\37777777777";
#define WIDE(s) L ## s
int m[] = WIDE("\x10000000");
int m2[] = WIDE("\x1"); char m3 = '\x1ff';
