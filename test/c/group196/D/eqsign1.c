/* a sign beside an assignment, white space behind it (1.6.196) */
#define SET(a, b) a =+ b
int f(int n, int m, float d) {
  n =+ 1;
  n =- 1; m =-1; n = + 1; n = -1;
  n =- m; m =+m; d =- 2.5;
  n
    =+ 1;
  n =+
    1;
  SET(n, 1);
  n =! m; n =~ m; m =& n == &m; 
  int k =+ 1; k == + 1; if ((n =- 1)) return 1;
  n +=- 1; n =(- 1); n =- -1;
  return "a =+ b"[0], n =- m;
}
