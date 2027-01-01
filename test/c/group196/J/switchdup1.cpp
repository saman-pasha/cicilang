// a switch's labels that share a value, at its end after its body's errors (1.6.214)
int f0(int e) {
 switch (e) {
 case 1: return 1;
 case 1: return zz; }
 return 0; }
int f1(int e) {
 switch (e) {
 case 1: return 1;
 case 1: return 2; }
 return zz; }
int f2(int e) {
 switch (e) {
 case 1: return 1; default: ; default: return zz; }
 return 0; }
int f3(int e) {
 switch (e) {
 case 1: return zz;
 case zy: return 2; case 1: ; }
 return 0; }
enum E4 { X4, Y4 };
int f4(int e) {
 switch (e) {
 case 1: return 1;
 case Y4: return 2; }
 return 0; }
enum E5 { X5, Y5 };
int f5(int e) {
 switch (e) {
 case 1: return 1;
 case Y5: return 2; case 2 - 1: ; case 4 - 3: ; case 'a': ; case 97: ; }
 return 0; }
int f6(int e) {
 switch (zz) {
 case 1: return 1;
 case 1: return 2; }
 return 0; }
struct S7 { }; int f7(S7 e) {
 switch (e) {
 case 1: return 1;
 case 1: return 2; }
 return 0; }
int f8(int e) {
 switch (e) {
 case 1: { int k = "a"; }
 case 1: nosuch(); break; default: e.x; default: ; }
 return 0; }
