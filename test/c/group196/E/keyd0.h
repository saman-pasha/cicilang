struct K { virtual int f(); virtual ~K() {} int z = 4; };
struct L { virtual ~L(); int y = 1; };
int other(); int third(K *k);
