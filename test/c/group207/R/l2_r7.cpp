#include <charconv>
int main(){ const char s[]="2.5"; double v; auto r=std::from_chars(s,s+3,v); float w; auto q=std::from_chars(s,s+3,w,std::chars_format::general); return !(v==2.5&&w==2.5f&&r.ptr==s+3&&q.ec==std::errc()); }
