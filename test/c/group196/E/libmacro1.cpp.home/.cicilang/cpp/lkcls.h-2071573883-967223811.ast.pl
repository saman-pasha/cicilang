:- discontiguous('$cpp_hdr_ast'/2).
:- discontiguous('$cpp_hdr_ast_ns'/2).
'$cpp_hdr_ast'(results,template(3,[tparam(type,'T',none)],declare(3,base([],[class(struct,results,[],[member(base([],[typedef('T')]),v,none),method(3,[const],base([],[int]),format,[param(base([],[int]),k)],false,block([return(3,bin(*,id(v),id(k)))])),template(3,[tparam(type,'U',none)],method(3,[const],base([],[int]),print,[param(base([],[typedef('U')]),u)],false,block([return(3,bin(+,id(v),id(u)))])))])])))).
'$cpp_hdr_ast_ns'(results,[lk]).
'$cpp_hdr_ast'(deep,declare(3,base([],[class(struct,deep,[base(none,tmpl(results,[base([],[long])]))],[method(3,[const],base([],[int]),clone,[],false,block([return(3,int(5))]))])]))).
'$cpp_hdr_ast_ns'(deep,[lk]).
