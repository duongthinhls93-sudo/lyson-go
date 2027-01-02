((a,b,c)=>{a[b]=a[b]||{}
a[b][c]=a[b][c]||[]
a[b][c].push({p:"main.dart.js_19",e:"beginPart"})})(self,"$__dart_deferred_initializers__","eventLog")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,A,D,G,F,C={bfc:function bfc(){},
bHy(d){var w,v,u,t,s,r,q,p=null,o="source",n=p,m=!1,l=p,k=p,j=p,i=!1
if(x.cc.b(d)){w=d.h(0,"title")
if(w==null)v=d.aj("title")
else v=!0
if(v)if(typeof w=="string"){u=d.h(0,"url")
if(u==null)v=d.aj("url")
else v=!0
if(v)if(typeof u=="string"){t=d.h(0,"date")
if(t==null)v=d.aj("date")
else v=!0
if(v){m=typeof t=="string"
if(m){n=d.h(0,o)
if(n==null)v=d.aj(o)
else v=!0
if(v)i=typeof n=="string"
j=t}}k=u}l=w}}if(i){s=A.bp(m?n:J.aK(d,o))
r=A.btv(k)
q=A.dQ(j)
if(r==null||q==null||r.geM()!=="https"||!B.aU0.n(0,r.gje())||l.length===0)return p
i=A.ap(J.aK(d,"topic"))
return new C.jM(l,k,s,i==null?"visit":i,q)}return p},
bGp(){var w,v=$.bqF
if($.bjH!=null&&v!=null&&new A.ak(Date.now(),0,!1).f4(v))return A.dS($.bjH,x.z)
w=$.bjG
return w==null?$.bjG=C.a_0().h1(new C.asR()):w},
a_0(){var w=0,v=A.w(x.z),u,t=2,s,r,q,p,o,n,m,l,k,j
var $async$a_0=A.x(function(d,e){if(d===1){s=e
w=t}while(true)switch(w){case 0:l=null
t=4
w=7
return A.l(A.AM(A.cJ("https://raw.githubusercontent.com/duongthinhls93-sudo/lyson-go/main/assets/data/news.json",0,null),null).hy(H.z9),$async$a_0)
case 7:r=e
if(r.b===200)l=D.af.ea(r.w)
t=2
w=6
break
case 4:t=3
k=s
w=6
break
case 3:w=2
break
case 6:o=l!=null&&C.bqG(l)!=null
if(o)A.cm("island_news_cache",l)
n=Date.now()
m=o?D.Yd:D.Yr
$.bqF=new A.ak(n,0,!1).bC(m.a)
q=null
t=9
w=12
return A.l($.pR().Vv("assets/data/news.json"),$async$a_0)
case 12:q=e
t=2
w=11
break
case 9:t=8
j=s
w=11
break
case 8:w=2
break
case 11:n=l
m=$.cg
m=m==null?null:A.ap(m.a.h(0,"island_news_cache"))
u=$.bjH=C.bGq(A.a([n,m,q],x.cm))
w=1
break
case 1:return A.u(u,v)
case 2:return A.t(s,v)}})
return A.v($async$a_0,v)},
bGq(d){var w,v,u,t,s,r
for(w=null,v=0;v<3;++v){u=d[v]
t=u==null?null:C.bqG(u)
if(t!=null)if(w!=null){s=t.a
r=w.a
if(s===r)s=0
else s=s<r?-1:1
s=s>0}else s=!0
else s=!1
if(s)w=t}s=w==null?null:w.b
return s==null?B.ok:s},
bqG(d){var w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f="checked_at",e="items"
try{w=D.K.eb(d,null)
v=w
u=null
t=!1
s=null
r=!1
q=null
p=null
k=!1
if(x.f.b(v)){if(t)j=u
else{t=!0
i=J.aK(v,f)
u=i
j=i}if(j==null)j=v.aj(f)
else j=!0
if(j){if(t)j=u
else{t=!0
i=J.aK(v,f)
u=i
j=i}if(typeof j=="string"){if(t)j=u
else{t=!0
i=J.aK(v,f)
u=i
j=i}q=A.bp(j)
if(r)j=s
else{r=!0
h=J.aK(v,e)
s=h
j=h}if(j==null)j=v.aj(e)
else j=!0
if(j){if(r)k=s
else{r=!0
h=J.aK(v,e)
s=h
k=h}k=x.W.b(k)}}}}if(k){if(r)k=s
else{r=!0
h=J.aK(v,e)
s=h
k=h}p=x.W.a(k)
k=q
o=A.a([],x.a)
for(j=J.ai(p);j.q();){n=j.gE()
m=C.bHy(n)
l=null
if(m!=null){l=m
J.f0(o,l)}}return new A.abB(k,o)}}catch(g){}return null},
jM:function jM(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
asR:function asR(){},
bUi(d){return A.j7(A.j7(d.toLowerCase(),A.a7("([a-z\xe0-\u1ef9])([\u0300-\u0323]+)",!0,!1,!1),new C.bhu(),null),A.a7("(?<!q)(o[\xe0\xe1\u1ea3\xe3\u1ea1\xe8\xe9\u1ebb\u1ebd\u1eb9]|u[\u1ef3\xfd\u1ef7\u1ef9\u1ef5])(?![a-z\xe0-\u1ef9\u0111])",!0,!1,!1),new C.bhv(),null)},
byw(d){var w=A.a7("[^0-9a-z\xe0-\u1ef9\u0111]+",!0,!1,!1)
return" "+D.d.ak(A.bv(d.toLowerCase(),w," "))+" "},
bhu:function bhu(){},
bhs:function bhs(d){this.a=d},
bht:function bht(d){this.a=d},
bhv:function bhv(){},
bhq:function bhq(d){this.a=d},
bhr:function bhr(d){this.a=d},
te(d){var w=B.a9u[A.kL(d)-1]+", "+A.ab(d)+"/"+A.a1(d)+"/"+A.ao(d),v=D.Bz[A.kL(d)-1]+", "+A.ab(d)+" "+D.fp[A.a1(d)-1]+" "+A.ao(d)
return $.d().a===D.b?v:w},
bbp(d){var w=""+A.ab(d)+"/"+A.a1(d),v=""+A.ab(d)+" "+D.fp[A.a1(d)-1]
return $.d().a===D.b?v:w},
bbq(d,e){var w,v=d.a,u=C.pG(v[1],v[4],e)
u.toString
w=C.pG(v[5],v[4],e)
if(w==null)w=u
if(u.j(0,w))v=C.te(u)
else{v=C.bbp(u)+" \u0111\u1ebfn "+C.bbp(w)+"/"+A.ao(w)
u=C.bbp(u)+" to "+C.bbp(w)+" "+A.ao(w)
if($.d().a===D.b)v=u}return v},
bvM(d){var w,v,u=" of lunar month ",t=d.a,s=t[1],r=t[5]
if(s===r){t=t[4]
r=t===1
w=r&&s<=10
v=""+s
if(w)w="m\xf9ng "+v+" T\u1ebft"
else{if(r)w="Gi\xeang"
else w=t===12?"Ch\u1ea1p":""+t
w="ng\xe0y "+v+" th\xe1ng "+w+" \xe2m l\u1ecbch"}s=r&&s<=10
v="day "+v
t=s?v+" of T\u1ebft":v+u+t
t=$.d().a===D.b?t:w}else{t=t[4]
s=""+s
r=""+r
w="days "+s
if(t===1){t="m\xf9ng "+s+" \u0111\u1ebfn m\xf9ng "+r+" T\u1ebft"
r=w+" to "+r+" of T\u1ebft"
if($.d().a===D.b)t=r}else{t=""+t
s=s+" v\xe0 "+r+" th\xe1ng "+t+" \xe2m l\u1ecbch"
t=w+" and "+r+u+t
t=$.d().a===D.b?t:s}}return t},
byp(d){var w,v,u,t,s,r,q,p,o,n,m=A.bA(A.ao(d),A.a1(d),A.ab(d),0,0,0,0,0),l=C.bhy(m).a[3],k=A.a([],x.aN)
for(w=[l,l+1],v=m.a,u=m.b,t=0;t<2;++t){s=w[t]
for(r=0;r<6;++r){q=B.u5[r]
p=q.a
o=C.pG(p[5],p[4],s)
n=!1
if(o!=null){n=o.a
if(n>=v)n=n===v&&o.b<u
else n=!0
n=!n}if(n){p=C.pG(p[1],p[4],s)
p.toString
k.push(new A.abT(p,q,s))}}}D.c.c0(k,new C.bhI())
return k},
VF(d,e){var w,v=A.a7("(?<!\\d)(20\\d\\d)(?!\\d)",!0,!1,!1).dd(D.c.L(d.b," "))
if(v!=null){w=v.b[1]
w.toString
return A.cw(w,null)}return d.Y("n\u0103m sau|sang n\u0103m|n\u0103m t\u1edbi",!0)!=null||d.W("next year",!0)!=null?A.ao(e)+1:null},
bQG(d,e,f){var w
if(d.Y("t\xe0u|v\xe9|ca n\xf4|ph\xf2ng|gi\xe1",!0)!=null||d.W("ferry|ferries|ticket|tickets|room|price",!0)!=null)return null
w=C.bOK(d,e)
if(w==null)w=C.bNg(d,e)
if(w==null)w=C.bPN(d,e)
if(w==null)w=C.bNS(d,e)
if(w==null)w=C.bOn(d,e)
return w==null?C.bQ_(d,e,f):w},
bOK(d,e){var w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g=null
for(w=0;w<5;++w){v=B.apG[w].a
u=v[0]
t=v[1]
s=v[2]
r=v[3]
q=v[4]
p=v[5]
if(!(d.Y(s,!0)!=null||d.W(r,!0)!=null))continue
if(d.b.length>7)v=!(d.Y("khi n\xe0o|ng\xe0y n\xe0o|ng\xe0y m\u1ea5y|ng\xe0y bao nhi\xeau|bao gi\u1edd|m\u1ea5y h\xf4m n\u1eefa|m\u1ea5y ng\xe0y n\u1eefa|bao nhi\xeau ng\xe0y n\u1eefa|c\xf2n bao nhi\xeau ng\xe0y|c\xf2n m\u1ea5y ng\xe0y|bao l\xe2u n\u1eefa|r\u01a1i v\xe0o|th\xe1ng m\u1ea5y|th\xe1ng n\xe0o|h\xf4m n\xe0o|ng\xe0y d\u01b0\u01a1ng|d\u01b0\u01a1ng l\u1ecbch|l\xe0 ng\xe0y|m\xf9ng m\u1ea5y|l\xfac n\xe0o|th\u1ee9 m\u1ea5y|m\u1ea5y d\u01b0\u01a1ng|m\u1ea5y|ng\xe0y",!0)!=null||d.W(y.c,!0)!=null)
else v=!1
if(v)return g
o=A.bA(A.ao(e),A.a1(e),A.ab(e),0,0,0,0,0)
n=C.VF(d,e)
v=n==null
m=C.pG(q,p,v?A.ao(e)-1:n)
l=A.ao(e)
k=o.a
j=o.b
while(!0){if(v){i=!0
if(m!=null){h=m.a
if(h>=k)i=h===k&&m.b<j}}else i=!1
if(!i)break
m=C.pG(q,p,l);++l}if(m==null)return g
v=""+q
k=p===12?"Ch\u1ea1p":""+p
k=u+", ng\xe0y "+v+" th\xe1ng "+k+" \xe2m l\u1ecbch, l\xe0 "+C.te(m)+"."
v=t+", day "+v+" of lunar month "+p+", is "+C.te(m)+"."
j=$.d().a===D.b
v=j?v:k
return new C.bF(v,g,"/handbook",D.p,B.a1,j?B.fq:B.fr,g,g,g)}return g},
bNg(d,a0){var w,v,u,t,s,r,q,p,o,n,m,l=null,k=" of lunar month ",j="/handbook",i=D.c.L(d.b," "),h=d.Y("\xe2m l\u1ecbch|\xe2m|ng\xe0y \xe2m|l\u1ecbch \xe2m",!0)!=null||d.W("lunar|lunar calendar",!0)!=null,g=A.a7("r\u1eb1m|ram ",!0,!1,!1),f=g.b.test(i),e=A.a7("(?:ng\xe0y |m\xf9ng |m\u1ed3ng |ngay |mung )?(\\d{1,2}|r\u1eb1m|ram)(?: th\xe1ng| thang|) (\\d{1,2}|gi\xeang|ch\u1ea1p|gieng|chap|t\u01b0)(?= |$)",!0,!1,!1).dd(i)
if(e!=null)g=(h||f||B.Hz.aj(e.b[2]))&&d.Y("d\u01b0\u01a1ng l\u1ecbch l\xe0|d\u01b0\u01a1ng l\xe0",!1)==null
else g=!1
if(g){g=e.b
w=g[1]
w.toString
v=A.h4(w,l)
if(v==null)v=15
w=g[2]
w.toString
u=A.h4(w,l)
if(u==null){g=B.Hz.h(0,g[2])
g.toString
u=g}g=!1
if(v>=1)if(v<=30)if(u>=1)if(u<=12)g=d.Y("khi n\xe0o|ng\xe0y n\xe0o|ng\xe0y m\u1ea5y|ng\xe0y bao nhi\xeau|bao gi\u1edd|m\u1ea5y h\xf4m n\u1eefa|m\u1ea5y ng\xe0y n\u1eefa|bao nhi\xeau ng\xe0y n\u1eefa|c\xf2n bao nhi\xeau ng\xe0y|c\xf2n m\u1ea5y ng\xe0y|bao l\xe2u n\u1eefa|r\u01a1i v\xe0o|th\xe1ng m\u1ea5y|th\xe1ng n\xe0o|h\xf4m n\xe0o|ng\xe0y d\u01b0\u01a1ng|d\u01b0\u01a1ng l\u1ecbch|l\xe0 ng\xe0y|m\xf9ng m\u1ea5y|l\xfac n\xe0o|th\u1ee9 m\u1ea5y|m\u1ea5y d\u01b0\u01a1ng|d\u01b0\u01a1ng",!0)!=null||d.W(y.c,!0)!=null
if(g){t=A.bA(A.ao(a0),A.a1(a0),A.ab(a0),0,0,0,0,0)
s=C.bhy(t).a[3]
r=C.VF(d,a0)
g=r==null
q=C.pG(v,u,g?s:r)
if(g)g=q==null||q.f4(t)
else g=!1
if(g)q=C.pG(v,u,s+1)
if(q==null)return l
g=v===15?"R\u1eb1m":"Ng\xe0y "+v
if(u===1)w="Gi\xeang"
else w=u===12?"Ch\u1ea1p":""+u
w=g+" th\xe1ng "+w+" \xe2m l\u1ecbch l\xe0 "+C.te(q)+"."
g="Day "+v+k+u+" is "+C.te(q)+"."
p=$.d().a===D.b
g=p?g:w
return new C.bF(g,l,j,D.p,B.a1,p?B.fq:B.fr,l,l,l)}}if(h)g=!(d.Y("h\xf4m nay|mai|ng\xe0y mai|m\u1ea5y|ng\xe0y m\u1ea5y|bao nhi\xeau|l\xe0 ng\xe0y",!0)!=null||d.W("today|tomorrow|what|date",!0)!=null)
else g=!0
if(g)return l
if(d.Y("l\u1ec5|h\u1ed9i|l\u1ec5 h\u1ed9i|khao l\u1ec1|\u0111ua thuy\u1ec1n|t\u1ecfi|t\u1ebft",!0)!=null||d.W("festival|festivals|garlic|ceremony|race|new year|tet",!0)!=null)return l
q=C.GZ(d,a0)
if(q==null)q=A.bA(A.ao(a0),A.a1(a0),A.ab(a0),0,0,0,0,0)
g=C.te(q)[0]
w=D.d.bT(C.te(q),1)
p=C.bhy(q).a
o=p[0]
n=p[2]
if(n===1)n="Gi\xeang"
else n=n===12?"Ch\u1ea1p":""+n
m=p[1]?" nhu\u1eadn":""
m=g.toUpperCase()+w+" l\xe0 ng\xe0y "+o+" th\xe1ng "+n+m+" n\u0103m "+C.beP(p[3])+"."
n=C.te(q)
o=p[0]
w=p[2]
g=p[1]?" (leap)":""
p=n+" is day "+o+k+w+g+", year "+C.beP(p[3])+"."
g=$.d().a===D.b
w=g?p:m
return new C.bF(w,l,j,D.p,B.a1,g?B.fq:B.fr,l,l,l)},
bPN(d,a0){var w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e=null
if(!(d.Y("t\u1ebft|t\u1ebft nguy\xean \u0111\xe1n|t\u1ebft \xe2m|m\xf9ng|m\u1ed3ng",!0)!=null||d.W("tet|lunar new year",!0)!=null)||d.Y("t\u1ebft d\u01b0\u01a1ng|t\u1ebft t\xe2y|trung thu|\u0111oan ng\u1ecd|\u0111ua thuy\u1ec1n|d\u1ed3i b\xf2ng|khao l\u1ec1",!0)!=null||d.W("mid autumn|boat race",!0)!=null)return e
w=A.bA(A.ao(a0),A.a1(a0),A.ab(a0),0,0,0,0,0)
v=A.a7("(?:m\xf9ng|m\u1ed3ng|mung|mong|day) (\\d{1,2})",!0,!1,!1).dd(D.c.L(d.b," "))
u=v==null
if(!u)t=d.Y("c\xf3 g\xec|ch\u01a1i g\xec|l\u1ec5 g\xec|l\xe0m g\xec",!0)!=null||d.W("what is on|what to do|what happens",!0)!=null
else t=!1
s=!t
if(s)r=!(d.Y(y.l,!0)!=null||d.W(y.c,!0)!=null)
else r=!1
if(r)return e
if(u)q=1
else{u=v.b[1]
u.toString
q=A.cw(u,e)}if(q<1||q>15)return e
p=C.VF(d,a0)
if(p==null)p=A.ao(w)
u=C.pG(q,1,p)
u.toString
if(C.VF(d,a0)==null&&u.f4(w)){++p
u=C.pG(q,1,p)
u.toString
o=u}else o=u
n=D.h.aM(o.cS(w).a,864e8)
u=A.a([],x.P)
for(m=0;m<6;++m){l=B.u5[m]
if(l.a[4]===1)u.push(l)}r=""+q
k="M\xf9ng "+r+" T\u1ebft "+C.beP(p)+" l\xe0 "+C.te(o)+"."
r="Day "+r+" of T\u1ebft "+C.beP(p)+" is "+C.te(o)+"."
j=$.d()
i=j.a===D.b
r=i?r:k
if(n>0&&n<400){k=""+n
h=" C\xf2n "+k+" ng\xe0y n\u1eefa."
k=" That is "+k+" days from now."
k=i?k:h}else k=""
if(q!==1&&s)u=""
else{s=i?"On the island at T\u1ebft":"D\u1ecbp n\xe0y \u0111\u1ea3o c\xf3"
i=A.a([],x.s)
for(h=u.length,m=0;m<u.length;u.length===h||(0,A.z)(u),++m){l=u[m]
g=l.a
f=g[6]
g=g[0]
g=j.a===D.b?g:f
i.push("\u2022 "+g+": "+C.bbq(l,p))}u="\n\n"+s+":\n\n"+D.c.L(i,"\n")}s=j.a===D.b
j=s?"T\u1ebft falls in the rough sea season and ferries may stop for days. Leave spare days for the trip back.":"T\u1ebft r\u01a1i v\xe0o m\xf9a bi\u1ec3n \u0111\u1ed9ng, t\xe0u c\xf3 th\u1ec3 d\u1eebng nhi\u1ec1u ng\xe0y. N\xean \u0111\u1ec3 d\u01b0 ng\xe0y v\u1ec1."
i=s?"Tet":"d\u1ecbp T\u1ebft"
s=s?B.fq:B.fr
return new C.bF(r+k+u,j,"/handbook",D.p,B.a1,s,i,e,e)},
bNS(d,e){var w,v,u,t,s,r,q,p,o,n,m,l,k,j=null
if(!(d.Y(y.l,!0)!=null||d.W(y.c,!0)!=null))return j
w=A.a([],x.P)
for(v=0;v<6;++v){u=B.u5[v]
t=u.a
s=t[2]
t=t[3]
if(d.Y(s,!0)!=null||d.W(t,!0)!=null)w.push(u)}if(w.length===0)return j
r=A.bA(A.ao(e),A.a1(e),A.ab(e),0,0,0,0,0)
q=D.c.gZ(w)
p=C.VF(d,e)
if(p==null)p=C.bhy(r).a[3]
if(C.VF(d,e)==null){t=q.a
t=C.pG(t[5],t[4],p).f4(r)}else t=!1
if(t)++p
t=""+p
s="Ng\xe0y l\u1ec5 n\u0103m "+t+", t\xednh theo \xe2m l\u1ecbch:\n\n"
t="Dates in "+t+", set by the lunar calendar:\n\n"
o=$.d()
t=o.a===D.b?t:s
s=A.a([],x.s)
for(n=w.length,v=0;v<w.length;w.length===n||(0,A.z)(w),++v){u=w[v]
m=u.a
l=m[6]
m=m[0]
m=o.a===D.b?m:l
l=C.bbq(u,p)
k=o.a===D.b?"which is":"t\u1ee9c"
s.push("\u2022 "+m+": "+l+", "+k+" "+C.bvM(u))}w=D.c.L(s,"\n")
s=o.a===D.b
o=s?y.Q:y.f
n=s?"festivals":"l\u1ec5 h\u1ed9i"
s=s?B.fq:B.fr
return new C.bF(t+w,o,"/handbook",D.p,B.a1,s,n,j,j)},
bOn(a1,a2){var w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h=null,g=y.f,f=y.Q,e="festivals",d="/handbook",a0={}
if(!(a1.Y("l\u1ec5|l\u1ec5 h\u1ed9i|l\u1ec5 g\xec|ng\xe0y l\u1ec5|h\u1ed9i|s\u1ef1 ki\u1ec7n|l\u1ec5 n\xe0o",!0)!=null||a1.W(y.G,!0)!=null))return h
w=A.a7("(?:th\xe1ng|thang) (\\d{1,2})(?! ?\\d)",!0,!1,!1).dd(D.c.L(a1.b," "))
if(w==null)if(a1.Y("th\xe1ng n\xe0y",!0)!=null||a1.W("this month",!0)!=null){v=A.a1(a2)
u=v}else{v=a1.Y("th\xe1ng sau|th\xe1ng t\u1edbi",!0)!=null||a1.W("next month",!0)!=null?D.h.a_(A.a1(a2),12)+1:0
u=v}else{v=w.b[1]
v.toString
u=A.cw(v,h)}a0.a=u
v=u===0?a0.a=D.c.nc(D.fp,new C.baa(a1))+1:u
if(v<1||v>12)return h
t=a1.Y("\xe2m l\u1ecbch|\xe2m",!0)!=null||a1.W("lunar",!0)!=null
v=C.byp(a2)
s=A.J(v).i("C<1>")
r=A.W(new A.C(v,new C.bab(a0,t),s),!0,s.i("E.E"))
q=A.aA(x.N)
s=A.a([],x.s)
for(v=r.length,p=0;p<v;++p){o=r[p]
n=o.b
m=n.a
if(q.H(0,m[6])){l=m[6]
m=m[0]
m=$.d().a===D.b?m:l
s.push("\u2022 "+m+": "+C.bbq(n,o.c)+" ("+C.bvM(n)+")")}}v=a0.a
n=""+v
m=t?" \xe2m l\u1ecbch":""
k="Th\xe1ng "+n+m
j=t?"Lunar month "+n:D.fp[v-1]
v=$.d()
n=v.a===D.b
if(n)k=j
if(s.length!==0){n=n?"has":"c\xf3"
s=D.c.L(s,"\n")
v=v.a===D.b
m=v?f:g
l=v?e:"l\u1ec5 h\u1ed9i"
v=v?B.fq:B.fr
return new C.bF(k+" "+n+":\n\n"+s,m,d,D.p,B.a1,v,l,h,h)}s=k+" m\xecnh ch\u01b0a th\u1ea5y l\u1ec5 h\u1ed9i l\u1edbn n\xe0o c\u1ee7a \u0111\u1ea3o."
m="I know of no big island festival in "+k+"."
if(n)s=m
n=n?"Coming up":"S\u1eafp t\u1edbi c\xf3"
m=C.bvS(a2)
v=v.a===D.b
l=v?f:g
i=v?e:"l\u1ec5 h\u1ed9i"
v=v?B.fq:B.fr
return new C.bF(s+"\n\n"+n+":\n\n"+m,l,d,D.p,B.a1,v,i,h,h)},
bvS(d){var w=C.byp(d)
w=A.ca(w,0,A.cP(4,"count",x.S),A.J(w).c)
return new A.a0(w,new C.bb0(),w.$ti.i("a0<az.E,h>")).L(0,"\n")},
bQ_(d,e,f){var w,v,u,t,s,r,q,p,o,n,m
if(d.Y("l\u1ec5|l\u1ec5 h\u1ed9i|l\u1ec5 g\xec|ng\xe0y l\u1ec5|h\u1ed9i|s\u1ef1 ki\u1ec7n|l\u1ec5 n\xe0o|ho\u1ea1t \u0111\u1ed9ng g\xec",!0)!=null||d.W(y.G,!0)!=null)w=!(d.Y("s\u1eafp t\u1edbi|s\u1eafp|t\u1edbi \u0111\xe2y|s\u1eafp di\u1ec5n ra|g\u1ea7n nh\u1ea5t|d\u1ecbp t\u1edbi|s\u1ef1 ki\u1ec7n|th\u1eddi gian t\u1edbi|\u0111ang c\xf3|h\xf4m nay|tu\u1ea7n n\xe0y|cu\u1ed1i tu\u1ea7n",!0)!=null||d.W("upcoming|next|coming|soon|event|events|today|this week",!0)!=null)
else w=!0
if(w)return null
w=A.a([],x.a)
for(v=J.ai(f),u=e.a,t=e.b;v.q();){s=v.gE()
if(s.d==="event"){r=s.e
q=r.a
if(q<=u)p=q===u&&r.b>t
else p=!0
r=!p&&D.h.aM(t-r.b+1000*(u-q),864e8)<=45}else r=!1
if(r)w.push(s)}o=A.ca(w,0,A.cP(2,"count",x.S),x.F).cq(0)
w=$.d()
v=w.a===D.b?"Coming up on the island":"L\u1ec5 h\u1ed9i s\u1eafp t\u1edbi tr\xean \u0111\u1ea3o"
u=C.bvS(e)
if(o.length===0)w=""
else{w=w.a===D.b?"In the news":"B\xe1o v\u1eeba \u0111\u01b0a"
t=A.a([],x.s)
for(s=o.length,n=0;n<o.length;o.length===s||(0,A.z)(o),++n){m=o[n]
t.push("\u2022 "+m.a+" ("+m.c+")")}w="\n\n"+w+":\n\n"+D.c.L(t,"\n")}t=$.d().a===D.b?y.Q:y.f
s=A.a([],x.s)
for(r=o.length,n=0;n<o.length;o.length===r||(0,A.z)(o),++n)s.push(o[n].b)
r=$.d().a===D.b
q=r?B.fq:B.fr
r=r?"festivals":"l\u1ec5 h\u1ed9i"
return new C.bF(v+":\n\n"+u+w,t,"/handbook",s,B.a1,q,r,null,null)},
bhI:function bhI(){},
baa:function baa(d){this.a=d},
bab:function bab(d,e){this.a=d
this.b=e},
bb0:function bb0(){},
bQS(a1,a2,a3,a4){var w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0=A.aA(x.Q)
for(w=a1.length,v=0;u=a1.length,v<u;a1.length===w||(0,A.z)(a1),++v)a0.H(0,a1[v].a)
t=u+a4.length>2?2:3
w=x.E
u=A.a([],w)
for(s=A.cU(a1,0,x.Y),r=J.ai(s.a),s=s.b,q=new A.cC(r,s);q.q();){p=q.c
p=p>=0?new A.c(s+p,r.gE()):A.a2(A.b5())
o=p.a
n=A.a([],w)
for(m=a4.length,v=0;v<a4.length;a4.length===m||(0,A.z)(a4),++v){l=a4[v]
if(l.a===o)n.push(l.b)}D.c.u(n,C.bPA(p.b,a2,a3,a0,t))
D.c.u(u,n)}for(w=a4.length,v=0;v<a4.length;a4.length===w||(0,A.z)(a4),++v){l=a4[v]
if(l.a>=a1.length)u.push(l.b)}w=x.d4
s=A.W(new A.C(u,new C.bcO(),w),!0,x.c9)
D.c.u(s,new A.C(u,new C.bcP(),w))
w=x.S
k=A.ca(s,0,A.cP(5,"count",w),A.J(s).c).cq(0)
j=a2.gJn()
s=x.N
u=A.aA(s)
for(r=k.length,v=0;v<k.length;k.length===r||(0,A.z)(k),++v){q=k[v].f
if(q!=null)u.H(0,q)}r=x.s
i=A.a([],r)
for(o=0;o<3;++o)for(q=k.length,v=0;v<k.length;k.length===q||(0,A.z)(k),++v){p=k[v].d
if(o<p.length&&!D.c.n(i,p[o]))i.push(p[o])}h=a2.gxP()
q=a0.jQ(B.aTl)
g=q.gc8(q)
q=x.U
p=g?3:4
q=A.vd(new A.C(i,new C.bcQ(),q),p,q.i("E.E"))
f=A.W(q,!0,A.y(q).i("E.E"))
if(g)if(a0.n(0,B.eX)||a0.n(0,B.eY))D.c.iP(f,0,h)
else D.c.H(f,h)
e=D.c.gN(k)
r=A.a([],r)
if(j.length!==0){q="Chuy\u1ebfn c\u1ee7a b\u1ea1n: "+D.c.L(j,", ")+"."
p="Your trip: "+D.c.L(j,", ")+"."
r.push($.d().a===D.b?p:q)}for(q=k.length,v=0;v<k.length;k.length===q||(0,A.z)(k),++v){d=k[v]
r.push("# "+d.b+"\n"+d.c)}r=D.c.L(r,"\n\n")
u=u.a===0?null:u.L(0," ")
q=A.cy(f)
p=A.ca(f,1,null,A.J(f).c).cq(0)
n=A.a([],x.n)
for(m=k.length,v=0;v<k.length;k.length===m||(0,A.z)(k),++v)D.c.u(n,k[v].e)
n=C.bPd(n)
n=A.ca(n,0,A.cP(2,"count",w),A.J(n).c).cq(0)
s=A.aA(s)
for(o=0;o<2;++o)for(w=k.length,v=0;v<k.length;k.length===w||(0,A.z)(k),++v){m=k[v].x
if(o<m.length&&!a0.n(0,B.aub.h(0,m[o])))s.H(0,m[o])}a0=A.vd(s,4,s.$ti.c)
return new C.bF(r,u,q,p,n,A.W(a0,!0,A.y(a0).i("E.E")),e.r,e.w,null)},
bPd(d){var w,v,u,t=A.F(x.N,x.bb)
for(w=d.length,v=0;v<d.length;d.length===w||(0,A.z)(d),++v){u=d[v]
t.p(0,u.b,u)}t=t.gb1()
return A.W(t,!0,A.y(t).i("E.E"))},
bPA(a1,a2,a3,a4,a5){var w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0=null
switch(a1.a.a){case 1:w=C.bMI(a1,a2,a4)
break
case 0:v=a3.b
u=a3.a
t=C.bm4(u,v)
s=C.bmc(t)
w=a1.b
r=C.GZ(w,v)
q=r==null?a2.f:r
if(q==null)if(t.length===0)q=a0
else{u.toString
r=C.bP7(u,v)
q=r}p=A.a(C.bx2(u,q,C.bm8(w),v).split("\n\n"),x.s)
w=$.d()
r=w.a===D.b?"Ferry between Sa K\u1ef3 and L\xfd S\u01a1n":"T\xe0u Sa K\u1ef3 \u2013 L\xfd S\u01a1n"
o=x.N
o=A.W(A.ca(p,0,A.cP(p.length-1,"count",x.S),o),!0,o)
if(a1.e){n=A.cy(t)
m=n==null?a0:n.f
if(m!=null){n=m.length!==0
l=m}else{l=a0
n=!1}if(n){n="\u0110i kho\u1ea3ng "+A.j(l)+"."
k="It takes about "+D.c.gN(t).gabu()+"."
o.push(w.a===D.b?k:n)}}if(a1.c){if(s==null)n=w.a===D.b?"The port schedule has no fares right now.":"L\u1ecbch c\u1ea3ng l\xfac n\xe0y kh\xf4ng ghi gi\xe1 v\xe9."
else{n=s.b
k=s.a
j=n===k
i=j?A.aY(n):A.aY(n)+" \u2013 "+A.aY(k)
h=n*2
g=k*2
f=h===g
e=f?A.aY(h):A.aY(h)+" \u2013 "+A.aY(g)
e="V\xe9 ng\u01b0\u1eddi l\u1edbn "+i+" m\u1ed9t l\u01b0\u1ee3t, kh\u1ee9 h\u1ed3i "+e+"."
n=j?A.aY(n):A.aY(n)+" \u2013 "+A.aY(k)
k=f?A.aY(h):A.aY(h)+" \u2013 "+A.aY(g)
k="An adult ticket is "+n+" one way, "+k+" return."
n=w.a===D.b?k:e}o.push(n)}o=D.c.L(o,"\n")
n=A.a([C.j6()],x.n)
w=w.a===D.b
k=w?y.n:y.J
j=w?"ferry":"l\u1ecbch t\xe0u"
w=w?B.a8M:B.akI
w=A.a([new C.hX(a1.d,r,o,B.an6,n,k,j,a0,w)],x.E)
break
case 2:w=A.a([C.bPI(a1,a2,a5)],x.E)
break
case 3:w=A.a([C.bvH("eat",a1,a5)],x.E)
break
case 4:w=A.a([C.bPW(a1,a4,a5)],x.E)
break
case 5:w=A.a([C.bvH("bike",a1,a5)],x.E)
break
case 6:w=A.a([C.bPB(a1,a2)],x.E)
break
case 7:d=C.bhV(a3.c,a1.b,a3.b)
w=$.d().a===D.b?"Weather":"Th\u1eddi ti\u1ebft"
r=d.f
r=A.a([new C.hX(a1.d,w,A.bv(d.a,"\n\n","\n"),B.an1,B.a1,d.b,d.r,a0,A.ca(r,0,A.cP(1,"count",x.S),A.J(r).c).cq(0))],x.E)
w=r
break
case 8:w=$.d()
r=w.a===D.b?"Trip plan":"L\u1ecbch tr\xecnh"
o="App x\u1ebfp \u0111\u01b0\u1ee3c l\u1ecbch"+(a2.gF(0)==null?"":" "+A.j(a2.gF(0)))+" theo gi\u1edd t\xe0u v\xe0 s\u1edf th\xedch c\u1ee7a b\u1ea1n. B\u1ea5m n\xfat b\xean d\u01b0\u1edbi, ch\u1ecdn ng\xe0y \u0111i l\xe0 xong."
n=a2.gF(0)
n="The app can plan "+(n==null?"your trip":n)+" around the ferry times and what you like. Tap the button below and choose your dates."
if(w.a===D.b)o=n
n=A.a([a2.gxP()],x.s)
w=w.a===D.b
k=w?"itinerary":"l\u1ecbch tr\xecnh"
r=A.a([new C.hX(!0,r,o,n,B.a1,a0,k,a0,w?B.ac_:B.apw)],x.E)
w=r
break
case 9:w=A.a([C.bUp(a2,a3,a4.n(0,B.bV)||a1.f===!0)],x.E)
break
default:w=a0}return w},
bMI(d,e,f){var w,v,u,t,s,r,q,p,o="Bi\u1ec3n \u0111\u1ed9ng th\xec ca n\xf4 ngh\u1ec9.",n="Boats stop when the sea is rough.",m=e.r===!0,l=f.n(0,B.j2)?null:C.bwV(m),k=$.d(),j=k.a===D.b,i=j?"Boat to \u0110\u1ea3o B\xe9":"Ca n\xf4 sang \u0110\u1ea3o B\xe9"
j=j?"It leaves from B\u1ebfn \u0110\xecnh port on the main island and takes about 30 minutes. The app has no fixed times, so ask at the pier the day before.":"\u0110i t\u1eeb c\u1ea3ng B\u1ebfn \u0110\xecnh tr\xean \u0110\u1ea3o L\u1edbn, kho\u1ea3ng 30 ph\xfat. App ch\u01b0a c\xf3 gi\u1edd ch\u1ea1y c\u1ed1 \u0111\u1ecbnh, b\u1ea1n h\u1ecfi \u1edf b\u1ebfn t\u1eeb h\xf4m tr\u01b0\u1edbc."
w=x.n
v=A.a([C.GV()],w)
if(m){k=k.a
u=k===D.b
t=u?n:o
u=u?"If you sleep on \u0110\u1ea3o B\xe9, take a morning ferry to the island so you can catch the boat.":"Ng\u1ee7 \u0110\u1ea3o B\xe9 th\xec n\xean ra \u0111\u1ea3o b\u1eb1ng chuy\u1ebfn t\xe0u s\xe1ng \u0111\u1ec3 k\u1ecbp ca n\xf4."
u=t+" "+u
s=u
u=k
k=s}else{k=k.a
u=k===D.b?n:o
s=u
u=k
k=s}u=u===D.b
t=u?"how do I get to":"\u0111\u01b0\u1eddng \u0111i th\u1ebf n\xe0o"
r=u?B.anx:B.ag9
q=new C.hX(d.d,i,j,B.Bm,v,k,"\u0110\u1ea3o B\xe9",t,r)
if(!d.c)return A.a([q],x.E)
k=l==null
if(k)j=u?"Boat fare":"Gi\xe1 v\xe9 ca n\xf4"
else j=u?"Boat fare, not the tour price":"Gi\xe1 v\xe9 ca n\xf4, kh\xe1c gi\xe1 tour"
i=A.a([C.blY(e.b)],x.s)
if(!k)i.push(l)
p=new C.hX(!0,j,D.c.L(i,"\n"),B.Bm,A.a([C.GV()],w),null,"\u0110\u1ea3o B\xe9",null,D.p)
k=d.b
k=k.Y(y.g,!0)!=null||k.W(y.y,!0)!=null||d.e
j=x.E
return k?A.a([q,p],j):A.a([p,q],j)},
bP7(d,e){var w,v,u,t,s,r,q,p=A.cQ(e)
for(w=d.f,v=w.length,u=0;u<w.length;w.length===v||(0,A.z)(w),++u){t=w[u]
s=t.a
r=s===p
if(r)q=0
else q=s<p?-1:1
if(q<0||d.jx(s,p)!==D.eL||t.c.length===0)continue
if(r&&A.d9(e)>=15)continue
return A.dQ(s)}return null},
bPI(d,e,a0){var w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g="stay",f=d.f
if(f==null)f=e.r
w=d.b
v=w.Y("d\u01b0\u1edbi|t\u1ea7m|kho\u1ea3ng|kh\xf4ng qu\xe1|t\u1ed1i \u0111a",!0)!=null||w.W("under|below|less than|around|about",!0)!=null?C.ahu(w.a):null
u=C.ahj(g,w,f,v)
w=x.S
t=A.F(x.N,w)
for(s=u.a,r=x.J,q=A.cU(s[0],0,r),p=J.ai(q.a),q=q.b,o=new A.cC(p,q);o.q();){n=o.c
n=n>=0?new A.c(q+n,p.gE()):A.a2(A.b5())
t.p(0,n.b.a,n.a)}r=A.W(s[0],!0,r)
D.c.c0(r,new C.bbw(d,v,t))
m=r.length-a0
l=e.b
if(l==null)l=0
t=$.d()
q=t.a===D.b
p=q?"Places to sleep":"Ch\u1ed7 ng\u1ee7"
if(f==null)q=""
else{o=f?" tr\xean \u0110\u1ea3o B\xe9":" tr\xean \u0110\u1ea3o L\u1edbn"
n=f?" on \u0110\u1ea3o B\xe9":" on the main island"
q=q?n:o}o=x.s
n=A.a([],o)
k=s[2]
if(k.length!==0){k="App ch\u01b0a ghi n\u01a1i n\xe0o "+D.c.L(k,", ")+"."
s="The app has no stay listed "+D.c.L(s[2],", ")+"."
n.push(t.a===D.b?s:k)}if(r.length===0)n.push(t.a===D.b?"The app has no place like that yet. See the full list.":"App ch\u01b0a c\xf3 n\u01a1i n\xe0o nh\u01b0 b\u1ea1n c\u1ea7n. B\u1ea1n xem danh s\xe1ch \u0111\u1ea7y \u0111\u1ee7.")
else{s=A.a([],o)
j=C.bxz(u)
if(j.length!==0){k="N\u01a1i ghi l\xe0 "+j+":"
i="Listed "+j+":"
s.push(t.a===D.b?i:k)}w=A.ca(r,0,A.cP(a0,"count",w),A.J(r).c)
D.c.u(s,new A.a0(w,C.blZ(),w.$ti.i("a0<az.E,h>")))
D.c.u(n,s)}if(m>0){w=""+m
s="C\xf2n "+w+" n\u01a1i n\u1eefa trong danh s\xe1ch."
w+=" more in the full list."
n.push(t.a===D.b?w:s)}if(l>2){w=""+l
s=""+D.h.aM(l+1,2)
r=w+" ng\u01b0\u1eddi th\xec c\u1ea7n kho\u1ea3ng "+s+" ph\xf2ng \u0111\xf4i."
s=w+" people need about "+s+" double rooms."
n.push(t.a===D.b?s:r)}w=D.c.L(n,"\n")
o=A.a([C.H3(g,f)],o)
h=C.bmp(g,f)
if(h!=null)o.push(h)
t=t.a===D.b
s=t?y.V:"Gi\xe1 \u0111\u1ec3 tham kh\u1ea3o, n\xean g\u1ecdi h\u1ecfi l\u1ea1i tr\u01b0\u1edbc."
r=t?"places to stay":"ch\u1ed7 \u1edf"
t=t?B.a8J:B.abj
return new C.hX(d.d,p+q,w,o,B.a1,s,r,null,t)},
bvH(d,e,f){var w,v,u,t,s,r,q,p,o,n,m,l=null,k=d==="bike",j=k?l:e.f,i=e.b,h=C.VZ(d,i,j),g=C.ahj(d,i,j,l)
i=g.a
w=A.W(i[0],!0,x.J)
D.c.c0(w,new C.bau(e))
v=w.length-f
if(k){u=$.d()
t=u.a===D.b?"Rentals":"Thu\xea xe"
s=t
t=u
u=s}else{u=$.d()
t=u.a===D.b
r=t?"Places to eat":"Qu\xe1n \u0103n"
if(j==null)t=""
else{q=j?" tr\xean \u0110\u1ea3o B\xe9":" tr\xean \u0110\u1ea3o L\u1edbn"
p=j?" on \u0110\u1ea3o B\xe9":" on the main island"
t=t?p:q}t=r+t
s=t
t=u
u=s}r=x.s
q=A.a([],r)
if(k&&e.f===!0)q.push(t.a===D.b?"The rentals in the app are all on the main island.":"Ch\u1ed7 thu\xea xe trong app \u0111\u1ec1u \u1edf \u0110\u1ea3o L\u1edbn.")
p=i[2]
if(p.length!==0){p="App ch\u01b0a ghi n\u01a1i n\xe0o "+D.c.L(p,", ")+"."
i="The app has no place listed "+D.c.L(i[2],", ")+"."
q.push(t.a===D.b?i:p)}if(w.length===0)q.push(h.a)
else{i=A.a([],r)
o=C.bxz(g)
if(o.length!==0){p="N\u01a1i ghi l\xe0 "+o+":"
n="Listed "+o+":"
i.push(t.a===D.b?n:p)}p=A.ca(w,0,A.cP(f,"count",x.S),A.J(w).c)
D.c.u(i,new A.a0(p,C.blZ(),p.$ti.i("a0<az.E,h>")))
D.c.u(q,i)}if(w.length!==0&&v>0){i=""+v
p="C\xf2n "+i+" n\u01a1i n\u1eefa trong danh s\xe1ch."
i+=" more in the full list."
q.push(t.a===D.b?i:p)}i=D.c.L(q,"\n")
r=A.a([C.H3(d,w.length===0?l:j)],r)
m=C.bmp(d,j)
if(m!=null)r.push(m)
if(D.c.b7(w,new C.bav()))w=t.a===D.b?y.V:"Gi\xe1 \u0111\u1ec3 tham kh\u1ea3o, n\xean g\u1ecdi h\u1ecfi l\u1ea1i tr\u01b0\u1edbc."
else w=l
t=h.f
return new C.hX(e.d,u,i,r,B.a1,w,h.r,l,A.ca(t,0,A.cP(1,"count",x.S),A.J(t).c).cq(0))},
bPW(d,e,f){var w,v,u,t,s="tour",r=null,q=d.b,p=d.f,o=p==null
if(o)w=e.n(0,B.bV)?!0:r
else w=p
v=C.VZ(s,q,w)
if(o)p=e.n(0,B.bV)?!0:r
u=C.ahj(s,q,p,r).a[0]
if(d.c)q=$.d().a===D.b?"Tour prices":"Gi\xe1 tour"
else q="Tour"
p=x.s
o=A.a([],p)
if(u.length===0)o.push(v.a)
else{w=A.ca(u,0,A.cP(f,"count",x.S),A.J(u).c)
D.c.u(o,new A.a0(w,C.blZ(),w.$ti.i("a0<az.E,h>")))}if(D.c.b7(u,new C.bbI()))o.push($.d().a===D.b?"The half-day \u0110\u1ea3o B\xe9 tour includes the boat both ways and activities, and returns the same day.":"Tour \u0110\u1ea3o B\xe9 n\u1eeda ng\xe0y \u0111\xe3 g\u1ed3m ca n\xf4 kh\u1ee9 h\u1ed3i v\xe0 \u0111i ch\u01a1i, v\u1ec1 trong ng\xe0y.")
o=D.c.L(o,"\n")
p=A.a(["/booking?seg=tour"],p)
w=$.d().a===D.b
t=w?y.V:"Gi\xe1 \u0111\u1ec3 tham kh\u1ea3o, n\xean g\u1ecdi h\u1ecfi l\u1ea1i tr\u01b0\u1edbc."
w=w?B.a9W:B.arw
return new C.hX(d.d,q,o,p,B.a1,t,s,r,w)},
bPB(d,e){var w,v,u,t,s,r,q,p,o,n,m="Ch\xf9a Hang",l=d.f===!0
if(l){w=x.L
v=A.W(new A.C(D.bF,new C.bbn(),w),!0,w.i("E.E"))}else{w=A.a([],x.r)
for(u=0;u<5;++u){t=A.dA(B.afB[u])
if(t!=null)w.push(t)}v=w}w=$.d()
s=w.a===D.b
r=s?"Things to see":"\u0110i ch\u01a1i"
q=l?" tr\xean \u0110\u1ea3o B\xe9":" tr\xean \u0110\u1ea3o L\u1edbn"
p=l?" on \u0110\u1ea3o B\xe9":" on the main island"
s=s?p:q
q=A.ca(v,0,A.cP(5,"count",x.S),A.J(v).c)
p=x.s
q=A.a([new A.a0(q,new C.bbo(),q.$ti.i("a0<az.E,h>")).L(0,", ")+"."],p)
o=e.e
if(o&&!l)q.push(w.a===D.b?"With small children: take an electric cart with a driver. At T\xf2 V\xf2 Gate and Hang C\xe2u the rocks are slippery and close to the waves, so keep children next to you.":"\u0110i v\u1edbi tr\u1ebb nh\u1ecf: xe \u0111i\u1ec7n c\xf3 t\xe0i x\u1ebf \u0111\u1ec3 \u0111i v\xf2ng \u0111\u1ea3o. \u1ede C\u1ed5ng T\xf2 V\xf2 v\xe0 Hang C\xe2u \u0111\xe1 tr\u01a1n, s\xe1t s\xf3ng, gi\u1eef tr\u1ebb b\xean c\u1ea1nh.")
else if(o)q.push(w.a===D.b?"The rocks are sharp and slippery, so keep children next to you.":"Gh\u1ec1nh \u0111\xe1 s\u1eafc v\xe0 tr\u01a1n, gi\u1eef tr\u1ebb b\xean c\u1ea1nh.")
q=D.c.L(q,"\n")
o=A.a([l?"/sight/sight_daobe":"/sights"],p)
n=l?"\u0110\u1ea3o B\xe9":null
if(w.a===D.b)w=A.a([l?"How do I get to \u0110\u1ea3o B\xe9?":m],p)
else w=A.a([l?"\u0110i \u0110\u1ea3o B\xe9 b\u1eb1ng g\xec?":m],p)
return new C.hX(d.d,r+s,q,o,B.a1,null,n,null,w)},
bUp(a5,a6,a7){var w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0=null,a1=", ",a2=a5.a,a3=a2==null,a4=D.h.cd(a3?2:a2,1,5)
a2=a5.b
w=a2==null
v=D.h.cd(w?2:a2,1,20)
a2=A.a([],x.x)
for(u=$.by().gbI(),t=u.length,s=a5.r,r=s!=null,q=0;q<t;++q){p=u[q]
if(p.c==="stay"&&p.h9(new A.ak(Date.now(),0,!1))!==D.dK&&r&&A.n0(p)===s)a2.push(p)}u=x.cn
o=A.W(new A.C(a2,new C.bhB(),u),!0,u.i("E.E"))
u=a6.b
n=C.bmc(C.bm4(a6.a,u))
t=a5.f
u=t==null?A.bA(A.ao(u),A.a1(u),A.ab(u)+1,0,0,0,0,0):t
t=x.N
r=A.aA(t)
m=a5.w
if(m!=null)r.H(0,m)
else{a2=o.length===0?A.ca(a2,0,A.cP(1,"count",x.S),x.J):o
r.u(0,J.n3(a2,new C.bhC(),t))}a2=A.aA(t)
if(!a7&&s!==!0)a2.H(0,"daobe")
t=n==null?a0:C.bys(n.b)+" \u2013 "+C.bys(n.a)+"\u0111"
l=A.bx0(new A.ho(u,a4,v,D.pq,D.e6,a0,a0,a0,a0,"",a2,r),t)
k=A.byl(l)
t=x.s
r=A.a([],t)
for(a2=l.length,q=0;q<l.length;l.length===a2||(0,A.z)(l),++q){j=l[q]
if(j.c==null){u=j.a
r.push(u[0].toLowerCase()+D.d.bT(u,1))}}a2=A.a([],t)
if(a3)a2.push($.d().a===D.b?"2 days, 1 night":"2 ng\xe0y 1 \u0111\xeam")
if(w)a2.push($.d().a===D.b?"2 people":"2 ng\u01b0\u1eddi")
a3=A.j(v)
w=A.j(a4)
u="\u01af\u1edbc t\xednh chi ph\xed cho "+a3+" ng\u01b0\u1eddi, "+w+" ng\xe0y"
s=v===1?"person":"people"
i=a4===1?"day":"days"
i="Estimated cost for "+a3+" "+s+", "+w+" "+i
a3=$.d()
w=a3.a===D.b?i:u
u=A.a([],t)
if(a2.length!==0){s="B\u1ea1n ch\u01b0a n\xf3i r\xf5 n\xean m\xecnh t\xednh t\u1ea1m "+D.c.L(a2,a1)+"."
a2="You did not say, so I assumed "+D.c.L(a2,a1)+"."
u.push(a3.a===D.b?a2:s)}for(a2=l.length,q=0;q<l.length;l.length===a2||(0,A.z)(l),++q){j=l[q]
h=j.c
if(h!=null){a3=h.b
s=h.a
a3=a3===s?A.aY(a3):A.aY(a3)+" \u2013 "+A.aY(s)
u.push("\u2022 "+j.a+": "+a3)}}a2=k.b
a3=k.a
s=a2===a3
i="C\u1ed9ng c\xe1c kho\u1ea3n tr\xean: "+(s?A.aY(a2):A.aY(a2)+" \u2013 "+A.aY(a3))+"."
g="These add up to "+(s?A.aY(a2):A.aY(a2)+" \u2013 "+A.aY(a3))+"."
s=$.d()
if(s.a===D.b)i=g
if(r.length===0)r=""
else{g=" Ch\u01b0a t\xednh: "+D.c.L(r,a1)+"."
r=" Not included: "+D.c.L(r,a1)+"."
r=s.a===D.b?r:g}u.push(i+r)
f=a5.c
if(f!=null){if(a2>f){a2-=f
a3="Ng\xe2n s\xe1ch "+A.aY(f)+" c\xf2n thi\u1ebfu \xedt nh\u1ea5t "+A.aY(a2)+"."
a2="Your "+A.aY(f)+" budget is short by at least "+A.aY(a2)+"."
a2=s.a===D.b?a2:a3}else{r=A.aY(f)
i=f-a3
g=i<0
e=A.aY(g?f-a2:i)
a3=f<a3
d=a3?", n\u1ebfu ch\u1ecdn n\u01a1i gi\xe1 th\u1ea5p":""
d="Ng\xe2n s\xe1ch "+r+" c\xf2n kho\u1ea3ng "+e+" cho c\xe1c kho\u1ea3n ch\u01b0a t\xednh"+d+"."
e=A.aY(f)
a2=A.aY(g?f-a2:i)
a3=a3?", if you choose the cheaper options":""
a3="Your "+e+" budget leaves about "+a2+" for the rest"+a3+"."
a2=s.a===D.b?a3:d}u.push(a2)}a2=D.c.L(u,"\n")
t=A.a([a5.gxP()],t)
a3=s.a===D.b
u=a3?y.V:"Gi\xe1 \u0111\u1ec3 tham kh\u1ea3o, n\xean g\u1ecdi h\u1ecfi l\u1ea1i tr\u01b0\u1edbc."
s=a3?"trip cost":"chi ph\xed chuy\u1ebfn \u0111i"
return new C.hX(!0,w,a2,t,B.a1,u,s,a0,a3?B.aaM:B.adg)},
bys(d){return A.j7(""+d,A.a7("\\B(?=(\\d{3})+$)",!0,!1,!1),new C.bhQ(),null)},
hX:function hX(d,e,f,g,h,i,j,k,l){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j
_.w=k
_.x=l},
bcO:function bcO(){},
bcP:function bcP(){},
bcQ:function bcQ(){},
bbw:function bbw(d,e,f){this.a=d
this.b=e
this.c=f},
bau:function bau(d){this.a=d},
bav:function bav(){},
bbI:function bbI(){},
bbn:function bbn(){},
bbo:function bbo(){},
bhB:function bhB(){},
bhC:function bhC(){},
bhQ:function bhQ(){},
GZ(d,e){var w,v,u,t,s,r,q,p,o,n=null,m=A.bA(A.ao(e),A.a1(e),A.ab(e),0,0,0,0,0)
if(d.Y("ng\xe0y m\u1ed1t|ng\xe0y kia|m\u1ed1t",!0)!=null||d.W("day after tomorrow",!0)!=null)return m.bC(1728e8)
if(d.Y("ng\xe0y mai|mai|s\xe1ng mai|chi\u1ec1u mai|b\u1eefa mai",!1)!=null||d.W("tomorrow",!0)!=null)return m.bC(864e8)
if(d.Y("h\xf4m nay|s\xe1ng nay|chi\u1ec1u nay|t\u1ed1i nay|tr\u01b0a nay",!0)!=null||d.W("today|tonight|this morning|this afternoon",!0)!=null)return m
w=A.a7("(?<!\\d)(\\d{1,2})[/-](\\d{1,2})(?!\\d)",!0,!1,!1).dd(d.a)
if(w==null)w=A.a7("ng\xe0y (\\d{1,2}) th\xe1ng (\\d{1,2})",!0,!1,!1).dd(D.c.L(d.b," "))
if(w==null){v=A.a7("ng\xe0y (\\d{1,2})(?! ?(?:th\xe1ng|\xe2m|\u0111\xeam|\\d))",!0,!1,!1).dd(D.c.L(d.b," "))
if(v==null)u=0
else{t=v.b[1]
t.toString
u=A.cw(t,n)}if(u<1||u>31)return n
s=A.bA(A.ao(e),A.a1(e),u,0,0,0,0,0)
r=s.f4(m)?A.bA(A.ao(e),A.a1(e)+1,u,0,0,0,0,0):s
return A.ab(r)===u?r:n}t=w.b
q=t[1]
q.toString
u=A.cw(q,n)
t=t[2]
t.toString
p=A.cw(t,n)
if(u<1||u>31||p<1||p>12)return n
o=A.bA(A.ao(e),p,u,0,0,0,0,0)
return o.f4(m)?A.bA(A.ao(e)+1,p,u,0,0,0,0,0):o},
bm8(d){if(d.Y("t\u1eeb l\xfd s\u01a1n|v\u1ec1 \u0111\u1ea5t li\u1ec1n|v\u1ec1 l\u1ea1i \u0111\u1ea5t li\u1ec1n|v\xf4 b\u1edd|v\u1ec1 nh\xe0|v\u1ec1 qu\xea|v\xf4 \u0111\u1ea5t li\u1ec1n|v\xe0o \u0111\u1ea5t li\u1ec1n|v\u1ec1 sa k\u1ef3|v\u1ec1 qu\u1ea3ng ng\xe3i|r\u1eddi \u0111\u1ea3o|t\xe0u v\u1ec1|chi\u1ec1u v\u1ec1|chuy\u1ebfn v\u1ec1|l\u01b0\u1ee3t v\u1ec1|v\xe0o b\u1edd|v\u1ec1 b\u1edd",!0)!=null||d.W("from ly son|to the mainland|leave the island|return ferry|return boat|ferry back|boat back|back to sa ky|way back",!0)!=null)return"L\xfd S\u01a1n"
if(d.Y("t\u1eeb sa k\u1ef3|ra \u0111\u1ea3o|ra l\xfd s\u01a1n|t\u1edbi l\xfd s\u01a1n|\u0111\u1ebfn l\xfd s\u01a1n|chi\u1ec1u \u0111i|l\u01b0\u1ee3t \u0111i|chuy\u1ebfn \u0111i ra",!0)!=null||d.W("from sa ky|to ly son|to the island|leave sa ky",!0)!=null)return"Sa K\u1ef3"
return null},
bx2(a1,a2,a3,a4){var w,v,u,t,s,r,q,p,o,n,m,l,k,j=y.J,i=y.n,h=": c\u1ea3ng b\xe1o kh\xf4ng xu\u1ea5t t\xe0u.",g=": the port says no ferries are running.",f=x.G,e=A.a([],f),d=a1==null,a0=d?null:a1.f
if(a0==null)a0=D.ol
w=a0.length
v=0
for(;v<a0.length;a0.length===w||(0,A.z)(a0),++v){u=a0[v]
t=u.a
s=""+A.ao(a4)+"-"+D.d.bd(D.h.k(A.a1(a4)),2,"0")+"-"+D.d.bd(D.h.k(A.ab(a4)),2,"0")
if(t===s)t=0
else t=t<s?-1:1
if(t>=0)e.push(u)}if(!d)d=e.length===0&&a1.c.a!==D.cm
else d=!0
if(d){f=$.d().a===D.b
e=f?"I could not load the latest ferry times, so I will not guess.":"M\xecnh ch\u01b0a t\u1ea3i \u0111\u01b0\u1ee3c l\u1ecbch t\xe0u m\u1edbi nh\u1ea5t, n\xean kh\xf4ng d\xe1m tr\u1ea3 l\u1eddi gi\u1edd t\xe0u."
f=f?i:j
return e+"\n\n"+f}d=x.s
r=A.a([],d)
q=a1.c
a0=q.a
if(a0!==D.cw)r.push(new A.C(A.a([q.gjo(),q.glP()],d),new C.bdj(),x.U).L(0,".\n"))
p=new C.bdk(a1,A.cQ(a4))
d=A.a([],f)
for(w=e.length,v=0;v<e.length;e.length===w||(0,A.z)(e),++v){u=e[v]
if(p.$1(u.a)===D.eL)d.push(u)}a0=a0===D.cm
if(!a0||d.length!==0||a2!=null){o=a1.Kv(a4)
if(o!=null){w="L\u1ecbch n\xe0y l\u1ea5y l\xfac "+o+", c\xf3 th\u1ec3 \u0111\xe3 thay \u0111\u1ed5i."
t="These times are from "+o+" and may have changed."
r.push($.d().a===D.b?t:w)}w=a2!=null
if(w){f=A.a([],f)
for(d=e.length,v=0;v<e.length;e.length===d||(0,A.z)(e),++v){u=e[v]
if(u.a===""+A.ao(a2)+"-"+D.d.bd(D.h.k(A.a1(a2)),2,"0")+"-"+D.d.bd(D.h.k(A.ab(a2)),2,"0"))f.push(u)}n=f}else n=a0?d:e
if(n.length===0&&w&&p.$1(A.cQ(a2))===D.cs){m=A.c_(A.ab(a2),A.a1(a2))
f=m+h
e=m+g
r.push($.d().a===D.b?e:f)}else if(n.length===0&&e.length!==0){a2.toString
f="C\u1ea3ng ch\u01b0a \u0111\u0103ng l\u1ecbch ng\xe0y "+A.c_(A.ab(a2),A.a1(a2))+". App c\xf3 l\u1ecbch t\u1edbi ng\xe0y "+D.c.gZ(e).gEU()+"."
e="The port has not posted ferries for "+A.c_(A.ab(a2),A.a1(a2))+" yet. The app has times up to "+D.c.gZ(e).gEU()+"."
r.push($.d().a===D.b?e:f)}for(f=n.length,e=a3==="Sa K\u1ef3",d=a3==="L\xfd S\u01a1n",v=0;v<n.length;n.length===f||(0,A.z)(n),++v){u=n[v]
a0=u.a
if(p.$1(a0)===D.kl){w=u.b
t=w+": ch\u01b0a ch\u1eafc c\xf3 t\xe0u. G\u1ecdi c\u1ea3ng tr\u01b0\u1edbc khi \u0111i."
u=A.dQ(a0)
if(u==null)a0=w
else{a0=A.a1(u)
s=""+A.ab(u)
l=s+"/"+a0
a0=s+" "+D.dD[a0-1]
s=$.d().a===D.b
a0=s?a0:l
a0=s?a0:w}a0+=": ferries may not run. Call the port before you go."
r.push($.d().a===D.b?a0:t)}else if(p.$1(a0)===D.cs){w=u.b
t=w+h
u=A.dQ(a0)
if(u==null)a0=w
else{a0=A.a1(u)
s=""+A.ab(u)
l=s+"/"+a0
a0=s+" "+D.dD[a0-1]
s=$.d().a===D.b
a0=s?a0:l
a0=s?a0:w}a0+=g
r.push($.d().a===D.b?a0:t)}else if(u.c.length===0){w=u.b
t=w+": c\u1ea3ng ch\u01b0a \u0111\u0103ng chuy\u1ebfn."
u=A.dQ(a0)
if(u==null)a0=w
else{a0=A.a1(u)
s=""+A.ab(u)
l=s+"/"+a0
a0=s+" "+D.dD[a0-1]
s=$.d().a===D.b
a0=s?a0:l
a0=s?a0:w}a0+=": the port has not posted any ferries yet."
r.push($.d().a===D.b?a0:t)}else{k=A.dQ(a0)
a0=u.b
if(!(k==null)){w=A.a1(k)
t=""+A.ab(k)
s=t+"/"+w
w=t+" "+D.dD[w-1]
t=$.d().a===D.b
w=t?w:s
if(t)a0=w}w=d?"":C.bwk(u,"Sa K\u1ef3",a4)
t=e?"":C.bwk(u,"L\xfd S\u01a1n",a4)
r.push(D.d.Ea(a0+":\n"+w+t))}}}f=D.c.ne(r)
e=$.d().a===D.b
if(D.d.n(f,e?"check with Sa K\u1ef3 port":"ki\u1ec3m tra l\u1ea1i v\u1edbi c\u1ea3ng"))f=e?"Sa K\u1ef3 port: 0255 3626 431.":"S\u1ed1 c\u1ea3ng Sa K\u1ef3: 0255 3626 431."
else f=e?i:j
r.push(f)
return D.c.L(r,"\n\n")},
bwk(d,e,f){var w,v,u,t,s,r,q=d.c,p=A.J(q).i("C<1>"),o=A.W(new A.C(q,new C.bbE(e),p),!0,p.i("E.E"))
D.c.c0(o,new C.bbF())
if(o.length===0){q=$.d().a===D.b
p=q?"From":"T\u1eeb"
q=q?"not posted yet":"c\u1ea3ng ch\u01b0a \u0111\u0103ng chuy\u1ebfn"
return"\u2022 "+p+" "+e+": "+q+"\n"}q=A.a([],x.s)
for(p=o.length,w=d.a+" ",v=0;v<o.length;o.length===p||(0,A.z)(o),++v){u=o[v]
t=u.a
s=w+D.d.bd(t,5,"0")
r=D.d.S(f.bR(),0,10)+" "+D.d.S(f.bR(),11,16)
if(s===r)s=0
else s=s<r?-1:1
if(s>0){if(u.w===0){s=$.d().a===D.b?"sold out":"h\u1ebft ch\u1ed7"
s=t+" ("+s+")"
t=s}q.push(t)}}p=$.d().a===D.b
w=p?"From":"T\u1eeb"
if(q.length===0)q=p?"no more ferries":"\u0111\xe3 h\u1ebft chuy\u1ebfn"
else q=D.c.L(q,", ")
return"\u2022 "+w+" "+e+": "+q+"\n"},
bx3(d,e,f,g){var w,v,u,t,s,r,q,p,o,n,m=null,l="/booking?seg=tau",k=$.d(),j=k.a===D.b
if(j){$label0$0:{if(B.ax===d){w=B.aqU
break $label0$0}w=B.aae
break $label0$0}v=w}else{$label1$1:{if(B.ax===d){w=B.aaE
break $label1$1}w=B.ar7
break $label1$1}v=w}u=j?"ferry":"l\u1ecbch t\xe0u"
if(d===B.ax){t=C.bm8(e)
s=e.Y("bi\u1ec3n \u0111\u1ed9ng|s\xf3ng l\u1edbn|s\xf3ng to|b\xe3o|gi\xf3 l\u1edbn|gi\xf3 m\u1ea1nh|\xe1p th\u1ea5p",!0)!=null||e.W("rough|storm|typhoon|big waves|bad weather",!0)!=null
r=C.bx2(f,C.GZ(e,g),t,g)
j=f==null
w=j?m:f.c.a===D.cm
q=e.Y("c\xf2n v\xe9|c\xf3 v\xe9|h\u1ebft v\xe9|c\xf2n ch\u1ed7|h\u1ebft ch\u1ed7|c\xf2n gh\u1ebf|c\xf2n bao nhi\xeau ch\u1ed7|c\xf2n bao nhi\xeau v\xe9|c\xf2n bao nhi\xeau gh\u1ebf",!0)!=null||e.W("seats|sold out|tickets left|available",!0)!=null
p=e.Y("ch\u1ea1y l\u1ea1i|c\xf3 t\xe0u l\u1ea1i|ho\u1ea1t \u0111\u1ed9ng l\u1ea1i|khi n\xe0o c\xf3 t\xe0u|bao gi\u1edd c\xf3 t\xe0u|bao gi\u1edd ch\u1ea1y",!0)!=null||e.W("run again|start again|resume|back to normal",!0)!=null
o=m
if(!j)if(w===!0){if(p){j=f.c.gDU()
if(j==null)k=k.a===D.b?'The port has not said when ferries will run again. Turn on "Tell me when ferries stop" on the Profile tab, under Ferry alerts, to get the news.':'C\u1ea3ng ch\u01b0a b\xe1o ng\xe0y t\xe0u ch\u1ea1y l\u1ea1i. B\u1eadt "B\xe1o khi t\xe0u ng\u1eebng ch\u1ea1y" \u1edf tab C\xe1 nh\xe2n, m\u1ee5c Th\xf4ng b\xe1o l\u1ecbch t\xe0u, app b\xe1o ngay khi c\xf3 tin m\u1edbi.'
else k=j}else k=o
o=k}else{if(s)k=k.a===D.b?"Ferries stop when the sea is rough. The port has posted:":"Bi\u1ec3n \u0111\u1ed9ng m\u1ea1nh th\xec t\xe0u d\u1eebng ch\u1ea1y. L\u1ecbch c\u1ea3ng \u0111ang \u0111\u0103ng:"
else if(q)k=k.a===D.b?'If the port says a ferry is full, it is marked "sold out" below. To know how many tickets are left, call the ticket office.':'Chuy\u1ebfn n\xe0o c\u1ea3ng ghi h\u1ebft v\xe9 th\xec c\xf3 ch\u1eef "h\u1ebft ch\u1ed7" b\xean d\u01b0\u1edbi. Mu\u1ed1n bi\u1ebft c\xf2n bao nhi\xeau v\xe9, b\u1ea1n g\u1ecdi ph\xf2ng v\xe9.'
else if(p)k=k.a===D.b?"The port has posted ferries:":"C\u1ea3ng \u0111ang c\xf3 l\u1ecbch t\xe0u:"
else k=o
o=k}k=o==null?r:o+"\n\n"+r
j=A.a([C.j6()],x.n)
if(t==="L\xfd S\u01a1n")j.push(C.GV())
return new C.bF(k,m,l,D.p,j,v,u,m,m)}n=C.bm4(f,g)
switch(d.a){case 1:j=C.bPn(n)
break
case 2:j=C.bPr(n)
break
case 3:j=k.a===D.b?"Buy ferry tickets at the port ticket office or on cangsaky.com.vn. The app does not sell tickets.\n\n\u2022 Bring your passport or ID, you need it to buy a ticket and to board\n\u2022 Buy ahead in summer and on holidays":"V\xe9 t\xe0u mua t\u1ea1i ph\xf2ng v\xe9 \u1edf c\u1ea3ng, ho\u1eb7c tr\xean trang cangsaky.com.vn. App ch\u01b0a b\xe1n v\xe9.\n\n\u2022 Mang gi\u1ea5y t\u1edd t\xf9y th\xe2n, c\u1ea7n khi mua v\xe9 v\xe0 khi l\xean t\xe0u\n\u2022 M\xf9a cao \u0111i\u1ec3m (h\xe8, l\u1ec5) n\xean mua tr\u01b0\u1edbc"
break
case 4:j=k.a===D.b?"Change or return a ticket at least 1 hour before the ferry leaves, at the ticket office or by calling the port.":"\u0110\u1ed5i ho\u1eb7c tr\u1ea3 v\xe9 ph\u1ea3i l\xe0m tr\u01b0\u1edbc gi\u1edd t\xe0u ch\u1ea1y \xedt nh\u1ea5t 1 ti\u1ebfng, t\u1ea1i ph\xf2ng v\xe9 ho\u1eb7c g\u1ecdi c\u1ea3ng."
break
case 5:j=D.M_.gca()
break
case 6:j=k.a===D.b?"No pets on board, according to the rules on the port website.":"Kh\xf4ng \u0111\u01b0\u1ee3c mang v\u1eadt nu\xf4i l\xean t\xe0u, theo quy \u0111\u1ecbnh tr\xean trang c\u1ee7a c\u1ea3ng."
break
case 7:j=D.LZ.gca()
break
case 8:j=k.a===D.b?"Be at the port 60 minutes before the ferry leaves.":"N\xean c\xf3 m\u1eb7t \u1edf c\u1ea3ng tr\u01b0\u1edbc gi\u1edd t\xe0u ch\u1ea1y 60 ph\xfat."
j=j+" "+D.LX.gca()
break
case 9:j=C.bMv(e)
break
case 10:j=k.a===D.b?"You can park at the port. The app does not have the price.":"\u1ede c\u1ea3ng c\xf3 ch\u1ed7 g\u1eedi xe, app ch\u01b0a c\xf3 gi\xe1."
j=j+" "+D.LY.gca()
break
case 11:j=k.a===D.b?"If you miss the ferry, call or go to the ticket office at once and ask about the next one. Tickets can only be changed at least 1 hour before departure.\n\n\u2022 Sa K\u1ef3 port: 0255 3626 431\n\u2022 B\u1ebfn \u0110\xecnh port: 0255 3879 999\n\nIf there are no more ferries that day, ask the place where you are staying about an extra night.":"L\u1ee1 t\xe0u th\xec g\u1ecdi ho\u1eb7c t\u1edbi ph\xf2ng v\xe9 \u1edf c\u1ea3ng ngay \u0111\u1ec3 h\u1ecfi chuy\u1ebfn sau. V\xe9 ch\u1ec9 \u0111\u1ed5i, tr\u1ea3 \u0111\u01b0\u1ee3c tr\u01b0\u1edbc gi\u1edd t\xe0u ch\u1ea1y \xedt nh\u1ea5t 1 ti\u1ebfng.\n\n\u2022 C\u1ea3ng Sa K\u1ef3: 0255 3626 431\n\u2022 C\u1ea3ng B\u1ebfn \u0110\xecnh: 0255 3879 999\n\nN\u1ebfu h\u1ebft chuy\u1ebfn trong ng\xe0y, h\u1ecfi n\u01a1i \u0111ang \u1edf v\u1ec1 vi\u1ec7c \u1edf th\xeam \u0111\xeam."
break
case 0:j=""
break
default:j=m}w=f==null?m:f.c.a===D.cm
if(w===!0)j=(k.a===D.b?"The port says ferries are not running now.":"C\u1ea3ng \u0111ang b\xe1o kh\xf4ng xu\u1ea5t t\xe0u.")+"\n\n"+j
k=k.a===D.b?y.n:y.J
w=A.a([C.j6()],x.n)
if(d===B.zX)w.push(C.GV())
return new C.bF(j,k,l,D.p,w,v,u,m,m)},
bmc(d){var w,v,u,t=A.a([],x.T)
for(w=d.length,v=0;v<d.length;d.length===w||(0,A.z)(d),++v)t.push(A.lN(d[v].r))
w=x.g
u=A.W(new A.iU(t,w),!0,w.i("E.E"))
if(u.length===0)return null
t=A.J(u).i("a0<1,k>")
w=new A.a0(u,new C.bdl(),t).dl(0,new C.bdm())
return new A.mM(new A.a0(u,new C.bdn(),t).dl(0,new C.bdo()),w)},
bm4(d,e){var w,v,u,t,s,r=A.a([],x.o),q=d==null?null:d.c.a===D.cm
if(q===!1)for(q=d.f,w=q.length,v=0;v<q.length;q.length===w||(0,A.z)(q),++v){u=q[v]
t=u.a
s=""+A.ao(e)+"-"+D.d.bd(D.h.k(A.a1(e)),2,"0")+"-"+D.d.bd(D.h.k(A.ab(e)),2,"0")
if(t===s)t=0
else t=t<s?-1:1
if(t>=0)D.c.u(r,u.c)}return r},
bPn(d){var w,v,u,t,s,r,q,p,o=C.bmc(d)
if(o==null)return $.d().a===D.b?"The port schedule has no fares right now, so I will not guess. See cangsaky.com.vn or call the ticket office.":"L\u1ecbch c\u1ee7a c\u1ea3ng l\xfac n\xe0y kh\xf4ng ghi gi\xe1 v\xe9, n\xean m\xecnh kh\xf4ng \u0111o\xe1n. B\u1ea1n xem tr\xean cangsaky.com.vn ho\u1eb7c g\u1ecdi ph\xf2ng v\xe9."
w=o.b
v=o.a
u=w===v
t=u?A.aY(w):A.aY(w)+" \u2013 "+A.aY(v)
s=w*2
r=v*2
q=s===r
p=q?A.aY(s):A.aY(s)+" \u2013 "+A.aY(r)
p="V\xe9 t\xe0u ng\u01b0\u1eddi l\u1edbn "+t+" m\u1ed9t l\u01b0\u1ee3t, theo l\u1ecbch c\u1ee7a c\u1ea3ng. Kh\u1ee9 h\u1ed3i l\xe0 hai l\u01b0\u1ee3t: "+p+".\n\nTr\u1ebb t\u1eeb 6 tu\u1ed5i ph\u1ea3i c\xf3 v\xe9 ri\xeang, h\u1ecfi ph\xf2ng v\xe9 v\u1ec1 gi\xe1."
u=u?A.aY(w):A.aY(w)+" \u2013 "+A.aY(v)
t=q?A.aY(s):A.aY(s)+" \u2013 "+A.aY(r)
t="An adult ferry ticket is "+u+" one way, from the port schedule. A return trip is two tickets: "+t+".\n\nChildren from age 6 need their own ticket. Ask about the fare."
return $.d().a===D.b?t:p},
bPr(d){var w,v,u,t,s,r=A.aA(x.N)
for(w=d.length,v=0;v<d.length;d.length===w||(0,A.z)(d),++v){u=d[v].f
t=A.bv(u,"ph\xfat","min")
t=A.bv(t,"gi\u1edd","h")
s=$.d()
if((s.a===D.b?t:u).length!==0){t=A.bv(u,"ph\xfat","min")
t=A.bv(t,"gi\u1edd","h")
r.H(0,s.a===D.b?t:u)}}if(r.a===0)r=$.d().a===D.b?"The island is almost 28 km from Sa K\u1ef3 port. The travel time is shown next to each ferry once the port posts them.":"\u0110\u1ea3o c\xe1ch c\u1ea3ng Sa K\u1ef3 g\u1ea7n 28 km. Th\u1eddi gian \u0111i ghi c\u1ea1nh t\u1eebng chuy\u1ebfn trong L\u1ecbch t\xe0u khi c\u1ea3ng \u0111\u0103ng l\u1ecbch."
else{w="T\xe0u cao t\u1ed1c t\u1eeb Sa K\u1ef3 ra L\xfd S\u01a1n m\u1ea5t kho\u1ea3ng "+r.L(0," ho\u1eb7c ")+", theo l\u1ecbch c\u1ee7a c\u1ea3ng. Bi\u1ec3n \u0111\u1ed9ng th\xec l\xe2u h\u01a1n."
r="The speedboat from Sa K\u1ef3 to L\xfd S\u01a1n takes about "+r.L(0," or ")+", from the port schedule. It takes longer in rough sea."
r=$.d().a===D.b?r:w}return r},
bMv(d){var w,v,u,t,s="C\xe1ch TP Qu\u1ea3ng Ng\xe3i kho\u1ea3ng 20 km, \u0111i xe kho\u1ea3ng 30 ph\xfat",r="About 20 km from Qu\u1ea3ng Ng\xe3i city, around 30 minutes by car",q=d.Y("s\xe2n bay|chu lai|\u0111\xe0 n\u1eb5ng|h\u1ed9i an|hu\u1ebf|nha trang|\u0111\xe0 l\u1ea1t|quy nh\u01a1n|s\xe0i g\xf2n|h\u1ed3 ch\xed minh|hcm|tphcm|tp hcm|h\xe0 n\u1ed9i|xe kh\xe1ch|xe bu\xfdt|xe bus|ga qu\u1ea3ng ng\xe3i|ga t\xe0u|t\xe0u h\u1ecfa|xe l\u1eeda|taxi",!0)!=null||d.W("airport|chu lai|da nang|danang|hoi an|hue|nha trang|hanoi|saigon|ho chi minh|train|train station|bus|taxi",!0)!=null,p=$.d(),o=p.a===D.b,n="C\u1ea3ng Sa K\u1ef3 \u1edf Th\xf4n \u0110\u1ecbnh T\xe2n, x\xe3 \u0110\xf4ng S\u01a1n, t\u1ec9nh Qu\u1ea3ng Ng\xe3i. "+(o?r:s)+".",m="Sa K\u1ef3 port is at Th\xf4n \u0110\u1ecbnh T\xe2n, x\xe3 \u0110\xf4ng S\u01a1n, t\u1ec9nh Qu\u1ea3ng Ng\xe3i. "+(o?r:s)+"."
if(o)n=m
if(!q){p=o?"Call the port first about parking and ticket office hours.":"C\u1ea7n g\u1eedi xe ho\u1eb7c h\u1ecfi gi\u1edd ph\xf2ng v\xe9 th\xec g\u1ecdi c\u1ea3ng tr\u01b0\u1edbc."
return n+"\n\n"+p}w=d.Y("\u0111\xe0 n\u1eb5ng|h\u1ed9i an|hu\u1ebf|quy nh\u01a1n|t\xe0u h\u1ecfa|xe l\u1eeda|ga t\xe0u|ga qu\u1ea3ng ng\xe3i|xe kh\xe1ch|xe bu\xfdt|xe bus",!0)!=null||d.W("da nang|danang|hoi an|hue|train|train station|bus",!0)!=null
o=p.a===D.b
v=o?"By plane: fly to Chu Lai airport, about 42 km from the port. A taxi is about 350,000 VND one way, or take a bus to Qu\u1ea3ng Ng\xe3i city.":"M\xe1y bay: bay t\u1edbi s\xe2n bay Chu Lai, c\xe1ch c\u1ea3ng kho\u1ea3ng 42 km. Taxi kho\u1ea3ng 350.000\u0111 m\u1ed9t chi\u1ec1u, ho\u1eb7c xe bu\xfdt v\u1ec1 TP Qu\u1ea3ng Ng\xe3i."
u=o?"From \u0110\xe0 N\u1eb5ng, H\u1ed9i An or Hu\u1ebf: take a train, bus or taxi to Qu\u1ea3ng Ng\xe3i city.":"T\u1eeb \u0110\xe0 N\u1eb5ng, H\u1ed9i An, Hu\u1ebf: \u0111i t\xe0u h\u1ecfa, xe kh\xe1ch ho\u1eb7c taxi t\u1edbi TP Qu\u1ea3ng Ng\xe3i."
o=o?"From Qu\u1ea3ng Ng\xe3i city: take a taxi or bus to the port, about 20 km.":"T\u1eeb TP Qu\u1ea3ng Ng\xe3i: \u0111i taxi ho\u1eb7c xe bu\xfdt ra c\u1ea3ng, kho\u1ea3ng 20 km."
t=A.a(["\u2022 "+v,"\u2022 "+u,"\u2022 "+o],x.s)
if(w)D.c.iP(t,0,D.c.hw(t,1))
o=p.a===D.b?"Every route goes to Sa K\u1ef3 port, then the speedboat to the island:":"M\u1ecdi \u0111\u01b0\u1eddng \u0111\u1ec1u t\u1edbi c\u1ea3ng Sa K\u1ef3, r\u1ed3i \u0111i t\xe0u cao t\u1ed1c ra \u0111\u1ea3o:"
v=D.c.L(t,"\n")
p=p.a===D.b?"Prices from VnExpress, July 2026. I do not have bus times, so ask the bus company first.":"Gi\xe1 theo VnExpress, th\xe1ng 7/2026. M\xecnh ch\u01b0a c\xf3 gi\u1edd xe, b\u1ea1n h\u1ecfi nh\xe0 xe tr\u01b0\u1edbc."
return o+"\n\n"+v+"\n\n"+n+"\n\n"+p},
bdj:function bdj(){},
bdk:function bdk(d,e){this.a=d
this.b=e},
bbE:function bbE(d){this.a=d},
bbF:function bbF(){},
kq:function kq(d,e){this.a=d
this.b=e},
bdl:function bdl(){},
bdm:function bdm(){},
bdn:function bdn(){},
bdo:function bdo(){},
bly(){return new A.ft(C.bN4(),x.az)},
bN4(){return function(){var w=0,v=1,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6
return function $async$bly(a7,a8,a9){if(a8===1){u=a9
w=v}while(true)switch(w){case 0:t=x.N,s=0
case 2:if(!(s<49)){w=4
break}r=D.bF[s]
q=r.a
p="/sight/"+q
o=r.b
n=r.CW
m=n.a
l=$.d()
k=D.c.gN((l.a===D.b?m:o).split(" ("))
o=r.e
m=n.d
if(l.a===D.b)o=m
m=k+" "
j=C.dU(m+o)
w=5
return a7.b=new C.kI(k,o,p,j.b,j.c),1
case 5:o=A.W(l.a===D.b?n.e:r.f,!0,t)
D.c.u(o,l.a===D.b?n.f:r.r)
i=l.a===D.b?n.w:r.ay
if(i!=null)o.push(i)
n=o.length
h=0
case 6:if(!(h<o.length)){w=8
break}g=o[h]
l=C.dU(m+g)
w=9
return a7.b=new C.kI(k,g,p,l.b,l.c),1
case 9:case 7:o.length===n||(0,A.z)(o),++h
w=6
break
case 8:q=D.HB.h(0,q)
if(q==null)q=D.C5
o=q.length
h=0
case 10:if(!(h<o)){w=12
break}f=q[h]
n=f.b
l=f.c
n=($.d().a===D.b?l:n).split("\n")
l=n.length
e=0
case 13:if(!(e<l)){w=15
break}d=n[e]
j=C.dU(m+d)
w=16
return a7.b=new C.kI(k,d,p,j.b,j.c),1
case 16:case 14:++e
w=13
break
case 15:case 11:++h
w=10
break
case 12:case 3:++s
w=2
break
case 4:s=0
case 17:if(!(s<3)){w=19
break}r=D.kQ[s]
t=r.a
a0=A.k9(t)
if(a0==null){w=18
break}q=$.d()
o=q.a
n=a0.a
o=o===D.b?F.oO.h(0,n).b:F.oO.h(0,n).a
n=A.J(o)
m=n.i("eF<1>")
l=new A.eF(o,1,null,m)
l.ka(o,1,null,n.c)
l=new A.bI(l,l.gF(0),m.i("bI<az.E>"))
t="/listen/"+t
n=r.b
m=m.i("az.E")
case 20:if(!l.q()){w=21
break}o=l.d
if(o==null)o=m.a(o)
if(q.a===D.b){j=D.ah.h(0,n)
if(j==null)j=n}else j=n
a1=C.dU(j+" "+o)
w=22
return a7.b=new C.kI(j,o,t,a1.b,a1.c),1
case 22:w=20
break
case 21:case 18:++s
w=17
break
case 19:t=$.bid(),q=x.s,s=0
case 23:if(!(s<5)){w=25
break}o=t[s].e,n=o.length,h=0
case 26:if(!(h<o.length)){w=28
break}a2=o[h]
m=a2.a
l=$.d()
if(l.a===D.b){j=D.ah.h(0,m)
m=j==null?m:j}j=a2.b
if(l.a===D.b){a1=D.ah.h(0,j)
j=a1==null?j:a1}j=A.a([j],q)
a3=a2.c
if(a3!=null){if(l.a===D.b){l=D.ah.h(0,a3)
if(l==null)l=a3}else l=a3
j.push(l)}l=D.c.L(j,"\n\n")
j=C.dU(m+" "+l)
w=29
return a7.b=new C.kI(m,l,"/handbook",j.b,j.c),1
case 29:case 27:o.length===n||(0,A.z)(o),++h
w=26
break
case 28:case 24:++s
w=23
break
case 25:t=$.ai1(),s=0
case 30:if(!(s<7)){w=32
break}a4=t[s]
o=a4.a
n=$.d()
if(n.a===D.b){m=D.ah.h(0,o)
o=m==null?o:m}m=a4.b
if(n.a===D.b){l=D.ah.h(0,m)
m=l==null?m:l}l=a4.c
if(n.a===D.b){n=D.ah.h(0,l)
if(n==null)n=l}else n=l
n=m+". "+n
m=C.dU(o+" "+n)
w=33
return a7.b=new C.kI(o,n,"/handbook",m.b,m.c),1
case 33:case 31:++s
w=30
break
case 32:s=0
case 34:if(!(s<6)){w=36
break}r=D.og[s]
t=r.b
o=$.d()
if(o.a===D.b){n=D.ah.h(0,t)
if(n==null)n=t}else n=t
m=A.a([],q)
l=r.e
if(l.length!==0){if(o.a===D.b){j=D.ah.h(0,l)
l=j==null?l:j}m.push(l)}l=r.f
D.c.u(m,new A.a0(l,A.ahh(),A.J(l).i("a0<1,h>")))
m=D.c.L(m," ")
l=C.dU(n+" "+m)
w=37
return a7.b=new C.kI(n,m,"/specialties",l.b,l.c),1
case 37:if(o.a===D.b){o=D.ah.h(0,t)
t=o==null?t:o}o=r.r
o=new A.a0(o,A.ahh(),A.J(o).i("a0<1,h>")).L(0," ")
n=C.dU(t+" "+o)
w=38
return a7.b=new C.kI(t,o,"/specialties",n.b,n.c),1
case 38:case 35:++s
w=34
break
case 36:t=$.by().gbI(),q=t.length,s=0
case 39:if(!(s<q)){w=41
break}d=t[s]
a5=d.r
w=a5.length!==0?42:43
break
case 42:o=d.b
n=$.d()
if(n.a===D.b){m=D.ah.h(0,o)
o=m==null?o:m}if(n.a===D.b){m=D.ah.h(0,a5)
a6=m==null?a5:m}else a6=a5
m=!1
if(n.a===D.b)if(a6===a5){m=A.a7("[\xe0-\u1ef9\u0111]",!1,!1,!1)
m=m.b.test(a5)}m=m?"In Vietnamese: "+a5:a6
l=d.w
if(n.a===D.b){n=D.ah.h(0,l)
if(n==null)n=l}else n=l
n=m+" "+n
m=C.dU(o+" "+n)
w=44
return a7.b=new C.kI(o,n,"/place/"+d.a,m.b,m.c),1
case 44:case 43:case 40:++s
w=39
break
case 41:t=$.cq().gbI(),q=t.length,s=0
case 45:if(!(s<q)){w=47
break}d=t[s]
o=d.a
w=A.dA(o)==null&&A.VY(d)==null?48:49
break
case 48:n=d.gdm()
m=d.grg()
l=C.dU(n+" "+m)
w=50
return a7.b=new C.kI(n,m,"/map?point="+o,l.b,l.c),1
case 50:case 49:case 46:++s
w=45
break
case 47:s=0
case 51:if(!(s<8)){w=53
break}g=D.Bf[s]
t=g.gjo()
q=g.gca()
o=C.dU(t+" "+q)
w=54
return a7.b=new C.kI(t,q,"/booking?seg=tau",o.b,o.c),1
case 54:case 52:++s
w=51
break
case 53:return 0
case 1:return a7.c=u,3}}}},
bow(d){var w=x.N,v=x.S
v=new C.akw(A.W(d,!0,d.$ti.i("E.E")),A.F(w,v),A.F(w,v))
v.anY(d)
return v},
bD_(d,e){var w,v,u,t,s,r,q,p,o,n,m=x.N,l=A.aA(m)
for(w=e.length,v=0;u=e.length,v<u;e.length===w||(0,A.z)(e),++v)for(u=C.dU(e[v]).b,t=u.length,s=0;s<u.length;u.length===t||(0,A.z)(u),++s)l.H(0,u[s])
for(v=0;v<e.length;e.length===u||(0,A.z)(e),++v)for(w=C.dU(e[v]).c,t=w.length,s=0;s<w.length;w.length===t||(0,A.z)(w),++s)l.H(0,w[s])
r=A.aA(m)
w=A.a([],x.s)
for(m=A.cU(d.b,0,m),u=J.ai(m.a),m=m.b,t=new A.cC(u,m),q=d.c;t.q();){p=t.c
p=p>=0?new A.c(m+p,u.gE()):A.a2(A.b5())
o=p.b
n=!1
if(!$.bi7().n(0,o))if(!$.bnn().n(0,o))if(!B.Nb.n(0,o))if(!l.n(0,o))if(!l.n(0,q[p.a])){p=A.a7("^\\d+[a-z]?$",!0,!1,!1)
p=!p.b.test(o)&&r.H(0,o)}else p=n
else p=n
else p=n
else p=n
else p=n
if(p)w.push(o)}return w},
kI:function kI(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
akw:function akw(d,e,f){this.a=d
this.b=e
this.c=f},
akx:function akx(){},
Ka(d,e,f,g,h,i,j,k,l,m,n,o,p,q,r){return new C.dK(j,d,k,r,q,i,f,l,g,m,h,p,o,n,e,!1)},
bNY(d){return C.bRU()},
no:function no(d,e){this.a=d
this.b=e},
dK:function dK(d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j
_.w=k
_.x=l
_.y=m
_.z=n
_.Q=o
_.as=p
_.at=q
_.ax=r
_.ay=s},
bef:function bef(){},
beg:function beg(){},
co(d,e,f,g,h,i,j,k,l,m,n){var w,v=null,u=m==null,t=u?v:m.a
if(t==null)t=""
if(j==null)w=v
else w=$.d().a===D.b?j.b:j.a
u=u?v:m.b
return C.Ka(t,d,new A.dO(u==null?"":u,f,D.p),e,g,h,D.p,v,n,i,w,B.ax,k,l,v)},
jw(d,e,f,g,h){var w=null
return C.Ka("",w,new A.dO("",D.p,D.p),e,f,D.p,D.p,B.ou,h,g,w,d,w,"/booking?seg=tau",w)},
pC(d,e,f,g,h){var w=null
return C.co(w,e,B.aO,f,B.aU,g,w,new C.ba7(d),w,w,h)},
hK(d,e,f,g,h,i,j,k){return C.co(f,g,B.aO,h,B.aU,i,null,null,j,new A.c("M\xecnh ch\u01b0a c\xf3 th\xf4ng tin v\u1ec1 "+d.a+". "+e.a,"I do not have information about "+d.b+" yet. "+e.b),k)},
buX(){var w,v,u,t,s,r,q="/booking?seg=tau",p=null,o="\u0111\u1ea3o b\xe9",n="dao be|small island",m="/handbook",l="/booking?seg=stay",k="/booking?seg=eat",j="/booking?seg=bike",i="/specialties",h="/itinerary",g=A.W(C.bQ1(),!0,x.l),f=x.s,e=A.a(["t\xe0u|v\xe9 t\xe0u|cao t\u1ed1c|t\xe0u cao t\u1ed1c|kh\u1ee9 h\u1ed3i|sa k\u1ef3","gi\xe1|bao nhi\xeau|bao nhi\xeau ti\u1ec1n|nhi\xeau ti\u1ec1n|m\u1ea5y ti\u1ec1n|t\u1ed1n|h\u1ebft bao nhi\xeau|chi ph\xed|ti\u1ec1n"],f)
g.push(C.jw(B.zW,A.a(["ferry|ferries|boat|boats|speedboat|ferry ticket|ferry tickets|sa ky","price|how much|cost|costs|fare|fares|expensive"],f),"taxi|bus|chu lai|da nang|airport|dao be|small island|luggage|child|children|kids|parking|how much time|how much luggage","taxi|xe kh\xe1ch|xe bu\xfdt|chu lai|\u0111\xe0 n\u1eb5ng|s\xe2n bay|\u0111\u1ea3o b\xe9|h\xe0nh l\xfd|h\xe0nh l\xed|kg|k\xfd|tr\u1ebb em|em b\xe9|g\u1eedi xe|bao nhi\xeau ph\xfat|bao nhi\xeau ti\u1ebfng|bao nhi\xeau km|m\u1ea5y tu\u1ed5i",e))
e=A.a(["gi\xe1 v\xe9|ti\u1ec1n v\xe9|v\xe9 bao nhi\xeau"],f)
g.push(C.jw(B.zW,A.a(["ticket price|fare|fares"],f),"","v\xe0o c\u1eeda|v\xe0o c\u1ed5ng|tham quan|\u0111\u1ea3o b\xe9",e))
e=A.a(["gi\u1ea3m gi\xe1|\u01b0u \u0111\xe3i|mi\u1ec5n v\xe9|khuy\u1ebfn m\xe3i|gi\u1ea3m v\xe9|gi\u1ea3m kh\xf4ng","v\xe9|t\xe0u|v\xe9 t\xe0u"],f)
g.push(C.hK(B.aAL,B.aDc,new C.b99(),A.a(["discount|discounts|reduced fare|cheaper ticket","ticket|tickets|ferry|boat|fare"],f),"","",q,e))
e=A.a(["\u0111\u1ea3o|l\xfd s\u01a1n|ra \u0111\u1ea3o","\u0111\u1ea5t li\u1ec1n|sa k\u1ef3|qu\u1ea3ng ng\xe3i|b\u1edd","bao xa|c\xe1ch|m\u1ea5y km|bao nhi\xeau km|h\u1ea3i l\xfd|xa kh\xf4ng|xa l\u1eafm kh\xf4ng"],f)
g.push(C.co(p,A.a(["island|ly son","mainland|sa ky|coast|shore","how far|distance|km"],f),B.aoS,"dao be|small island|airport|city",B.amd,"\u0111\u1ea3o b\xe9|s\xe2n bay|th\xe0nh ph\u1ed1|tp|ra c\u1ea3ng|t\u1edbi c\u1ea3ng",p,p,q,B.aKV,e))
e=A.a(["m\xe1y bay|tr\u1ef1c th\u0103ng|th\u1ee7y phi c\u01a1|s\xe2n bay|chuy\u1ebfn bay","l\xfd s\u01a1n|\u0111\u1ea3o|ra"],f)
g.push(C.co(p,A.a(["plane|flight|flights|helicopter|fly|airport","ly son|island"],f),B.aO,"garlic|carry|from|drone|port|chu lai|da nang|get to",B.aU,"t\u1ecfi|n\u01b0\u1edbc m\u1eafm|mang|g\u1eedi|kh\xf4ng ng\u01b0\u1eddi l\xe1i|chu lai|\u0111\xe0 n\u1eb5ng|t\u1eeb|c\u1ea3ng",p,p,q,B.aEF,e))
e=A.a(["t\xe0u|v\xe9 t\xe0u|cao t\u1ed1c|t\xe0u cao t\u1ed1c|kh\u1ee9 h\u1ed3i|sa k\u1ef3|ra \u0111\u1ea3o|ra l\xfd s\u01a1n|\u0111i t\xe0u","bao l\xe2u|m\u1ea5t bao l\xe2u|m\u1ea5y ti\u1ebfng|m\u1ea5y ph\xfat|bao nhi\xeau ph\xfat|bao nhi\xeau ti\u1ebfng|l\xe2u kh\xf4ng|c\xf3 l\xe2u|nhanh kh\xf4ng"],f)
g.push(C.jw(B.zY,A.a(["ferry|ferries|boat|boats|speedboat|ferry ticket|ferry tickets|sa ky|crossing","how long|how much time|travel time|duration|take"],f),"before|early|dao be|small island","tr\u01b0\u1edbc|s\u1edbm|\u0111\u1ea3o b\xe9|v\xf2ng \u0111\u1ea3o|c\xf2n",e))
e=A.a(["v\xe9|v\xe9 t\xe0u","mua|\u0111\u1eb7t|\u0111\u1eb7t tr\u01b0\u1edbc|online|tr\xean m\u1ea1ng|qua m\u1ea1ng|tr\u1ef1c tuy\u1ebfn|\u1edf \u0111\xe2u|b\xe1n v\xe9|ph\xf2ng v\xe9|c\xf2n v\xe9|\u0111\u1ea1i l\xfd"],f)
g.push(C.jw(B.a0X,A.a(["ticket|tickets|ferry ticket|ferry tickets","buy|book|online|where|get|ticket office|available"],f),"child|children|kids|change|refund|entrance","tr\u1ebb em|em b\xe9|b\xe9|tu\u1ed5i|\u0111\u1ed5i v\xe9|tr\u1ea3 v\xe9|ho\xe0n v\xe9|ch\xf9a|\u0111\u1ea3o b\xe9|mua v\xe9 kh\xf4ng",e))
e=A.a(["v\xe9|v\xe9 t\xe0u|chuy\u1ebfn","\u0111\u1ed5i|\u0111\u1ed5i v\xe9|tr\u1ea3|tr\u1ea3 v\xe9|ho\xe0n|ho\xe0n v\xe9|h\u1ee7y v\xe9|h\u1ee7y|d\u1eddi|d\u1eddi ng\xe0y"],f)
g.push(C.jw(B.a0Y,A.a(["ticket|tickets|ferry|booking","change|refund|cancel|return my|return a ticket|reschedule"],f),"change language|return ferry|cancelled","h\u1ee7y chuy\u1ebfn|b\u1ecb h\u1ee7y",e))
e=A.a(["h\xe0nh l\xfd|h\xe0nh l\xed|vali|qu\xe1 c\xe2n|bao nhi\xeau kg|m\u1ea5y kg|bao nhi\xeau k\xfd|m\u1ea5y k\xfd|th\xf9ng h\xe0ng"],f)
g.push(C.jw(B.a0Z,A.a(["luggage|baggage|suitcase|bags|heavy bag"],f),"plane|flight|garlic","m\xe1y bay|chu\u1ea9n b\u1ecb|t\u1ecfi|h\u1ea3i s\u1ea3n|t\xf4m|m\u1ef1c|cua",e))
e=A.a(["chuy\u1ebfn|chuy\u1ebfn t\xe0u","c\xf2n kh\xf4ng|c\xf2n ch\u1ed7|m\u1ea5y gi\u1edd|ch\u1ea1y|chuy\u1ebfn n\xe0o|s\u1edbm|s\u1edbm nh\u1ea5t|cu\u1ed1i|\u0111\u1ea7u|ti\u1ebfp theo|k\u1ebf ti\u1ebfp|v\u1ec1|ra \u0111\u1ea3o|h\xf4m nay|ng\xe0y mai|mai|s\xe1ng|chi\u1ec1u|10h30|7h15"],f)
g.push(C.jw(B.ax,A.a(["boat|ferry|sailing","next|first|last|leave|leaving|depart|schedule"],f),"price|cost|miss|missed","chuy\u1ebfn \u0111i|gi\xe1|bao nhi\xeau ti\u1ec1n|chuy\u1ebfn bay|l\u1ee1|tr\u1ec5",e))
e=A.a(["v\u1ec1 \u0111\u1ea5t li\u1ec1n|v\u1ec1 l\u1ea1i \u0111\u1ea5t li\u1ec1n|v\xe0o \u0111\u1ea5t li\u1ec1n|v\xf4 \u0111\u1ea5t li\u1ec1n|v\xe0o b\u1edd|v\u1ec1 b\u1edd|v\xf4 b\u1edd|r\u1eddi \u0111\u1ea3o|ra \u0111\u1ea3o","m\u1ea5y gi\u1edd|chuy\u1ebfn|gi\u1edd n\xe0o|l\xfac n\xe0o|h\xf4m nay|mai|ng\xe0y mai|s\xe1ng|chi\u1ec1u|\u0111\u01b0\u1ee3c ch\u01b0a|khi n\xe0o"],f)
g.push(C.jw(B.ax,A.a(["to the mainland|leave the island","when|time|today|tomorrow"],f),"","gi\xe1|bao xa|m\u1ea5t bao l\xe2u|c\xe1ch",e))
e=A.a(["b\u1ea7u|c\xf3 b\u1ea7u|mang b\u1ea7u|mang thai|c\xf3 thai|b\xe0 b\u1ea7u|thai|b\u1ec7nh tim|huy\u1ebft \xe1p|m\u1edbi m\u1ed5","t\xe0u|\u0111i|ra \u0111\u1ea3o|\u0111\u01b0\u1ee3c kh\xf4ng|thu\u1ed1c"],f)
g.push(C.co(new C.b9a(),A.a(["pregnant|heart condition|high blood pressure","ferry|boat|travel|go|can"],f),B.BI,"",B.Ct,"",p,p,q,B.aLB,e))
e=A.a(["ch\xf3|m\xe8o|ch\xf3 m\xe8o|th\xfa c\u01b0ng|v\u1eadt nu\xf4i|th\xfa nu\xf4i","t\xe0u|mang|\u0111em|d\u1eaft|\u0111i c\xf9ng|theo"],f)
g.push(C.jw(B.a1_,A.a(["dog|cat|pet|pets"],f),"","",e))
e=A.a(["tr\u1ebb em|em b\xe9|b\xe9|tr\u1ebb nh\u1ecf|con n\xedt|con|tu\u1ed5i|tr\u1ebb","v\xe9|v\xe9 t\xe0u|mua v\xe9|t\xe0u"],f)
g.push(C.jw(B.a10,A.a(["child|children|kids|kid|baby|toddler|infant","ticket|tickets|fare|ferry|boat"],f),n,o,e))
e=A.a(["c\u1ea3ng|b\u1ebfn|t\xe0u|b\u1ebfn t\xe0u|ga","tr\u01b0\u1edbc bao l\xe2u|s\u1edbm bao l\xe2u|tr\u01b0\u1edbc m\u1ea5y|tr\u01b0\u1edbc bao nhi\xeau|\u0111\u1ebfn s\u1edbm|c\xf3 m\u1eb7t|ra s\u1edbm|t\u1edbi s\u1edbm|\u0111\u1ebfn tr\u01b0\u1edbc|t\u1edbi tr\u01b0\u1edbc"],f)
g.push(C.jw(B.a11,A.a(["port|ferry|boat|pier|check in","how early|early|before the ferry|in advance|arrive"],f),"","",e))
e=A.a(["sa k\u1ef3|c\u1ea3ng sa k\u1ef3|c\u1ea3ng|b\u1ebfn c\u1ea3ng","\u1edf \u0111\xe2u|bao xa|c\xe1ch|\u0111i t\u1eeb|t\u1eeb|\u0111\u01b0\u1eddng \u0111i|xe kh\xe1ch|xe bu\xfdt|\u0111i th\u1ebf n\xe0o|\u0111\u1ecba ch\u1ec9|m\u1ea5y km|xa kh\xf4ng|\u0111i ki\u1ec3u g\xec"],f)
g.push(C.jw(B.t1,A.a(["sa ky|sa ky port|port","where|how far|how do i get|get to|address|from the airport|airport|bus|train station"],f),"ben dinh|chua|time|first boat|ferry time|parking|phone number|leave","b\u1ebfn \u0111\xecnh|ch\xf9a|hang|t\xf2 v\xf2|l\u1ecbch t\xe0u|gi\u1edd t\xe0u|m\u1ea5y gi\u1edd|t\u1eeb sa k\u1ef3 ra|chuy\u1ebfn|c\xf3 t\xe0u|g\u1eedi xe|s\u1ed1 \u0111i\u1ec7n tho\u1ea1i",e))
e=A.a(["s\xe2n bay|chu lai|\u0111\xe0 n\u1eb5ng|qu\u1ea3ng ng\xe3i|h\u1ed9i an|s\xe0i g\xf2n|h\xe0 n\u1ed9i","ra \u0111\u1ea3o|ra l\xfd s\u01a1n|t\u1edbi l\xfd s\u01a1n|\u0111\u1ebfn l\xfd s\u01a1n|\u0111i l\xfd s\u01a1n|t\u1edbi c\u1ea3ng|\u0111\u1ebfn c\u1ea3ng|ra c\u1ea3ng|\u0111i th\u1ebf n\xe0o"],f)
g.push(C.jw(B.t1,A.a(["airport|chu lai|da nang|quang ngai city|hoi an|hanoi|saigon","get to|to the port|to ly son|to the island|how|coming from|come from|from da nang|arrive at"],f),"","",e))
e=A.a(["g\u1eedi xe|\u0111\u1ec3 \xf4 t\xf4|\xf4 t\xf4 g\u1eedi|g\u1eedi \xf4 t\xf4|\u0111\u1ec3 xe \u1edf c\u1ea3ng|gi\u1eef xe|\u0111\u1eadu xe|\u0111\u1ed7 xe|b\xe3i gi\u1eef xe|b\xe3i g\u1eedi xe"],f)
g.push(C.jw(B.a0W,A.a(["park my car|park the car|car park|parking|leave my car"],f),"thoi loi","th\u1edbi l\u1edbi",e))
e=A.a(["l\u1ee1|tr\u1ec5|nh\u1ee1|mu\u1ed9n|kh\xf4ng k\u1ecbp","t\xe0u|chuy\u1ebfn|chuy\u1ebfn t\xe0u"],f)
g.push(C.jw(B.zX,A.a(["miss|missed|late for","ferry|boat"],f),"","",e))
e=A.a(["c\u1ea3ng|b\u1ebfn|c\u1ea3ng sa k\u1ef3|b\u1ebfn \u0111\xecnh|ph\xf2ng v\xe9|nh\xe0 t\xe0u|h\xe3ng t\xe0u","s\u1ed1 \u0111i\u1ec7n tho\u1ea1i|\u0111i\u1ec7n tho\u1ea1i|li\xean h\u1ec7|hotline|g\u1ecdi|s\u1ed1|zalo"],f)
g.push(C.co(p,A.a(["port|ticket office|ferry office","phone|phone number|number|contact|call"],f),B.aO,"",B.aU,"b\u01b0u \u0111i\u1ec7n",p,new C.b9b(),p,p,e))
e=A.a(["b\u1ebfn t\xe0u|b\u1ebfn c\u1ea3ng|c\u1ea3ng|c\u1ea3ng b\u1ebfn \u0111\xecnh","t\xean g\xec|t\xean l\xe0 g\xec|c\u1eadp b\u1ebfn|c\u1eadp c\u1ea3ng|\u1edf l\xfd s\u01a1n|tr\xean \u0111\u1ea3o|b\u1ebfn n\xe0o|c\u1ea3ng n\xe0o"],f)
g.push(C.co(p,A.a(["port|pier|harbor","which|name|on ly son|arrive at"],f),B.aO,"",B.aU,"c\u1ea3ng c\xe1|s\u1ed1 \u0111i\u1ec7n tho\u1ea1i|bao xa|c\xe1ch",p,p,"/map?point=sight_cang",B.aHd,e))
e=A.a(["cho \u0111\u1ee1 say|\u0111\u1ee1 say|b\u1edbt say|kh\u1ecfi say|ng\u1ed3i ch\u1ed7 n\xe0o|\u0111\u1ee1 l\u1eafc|say s\xf3ng|say t\xe0u|say t\xe0u xe|say xe|ch\u1ed1ng say|bu\u1ed3n n\xf4n|\xf3i|thu\u1ed1c say|b\u1ecb say|say kh\xf4ng|c\xf3 say|hay say"],f)
g.push(C.co(p,A.a(["seasick|sea sick|seasickness|motion sickness|sick on the boat"],f),B.aO,"",B.aU,"",B.aBP,p,m,B.aGL,e))
e=A.a(["xe|xe m\xe1y|xe h\u01a1i|\xf4 t\xf4|xe \u0111\u1ea1p|ph\xe0","l\xean t\xe0u|theo t\xe0u|qua \u0111\u1ea3o|ra \u0111\u1ea3o|b\u1eb1ng ph\xe0|ph\xe0|\u0111i ph\xe0"],f)
g.push(C.hK(B.aDU,B.aOh,new C.b9m(),A.a(["motorbike|car|bike|bicycle","on the ferry|on the boat|onto the ferry|bring my|take my"],f),"rent|park","thu\xea|g\u1eedi xe",q,e))
e=A.a(["t\xe0u c\xe1|ghe|ghe c\xe1|ca n\xf4 nh\u1ecf|thu\xea t\xe0u|thu\xea ca n\xf4|thu\xea ghe|bao t\xe0u","ra \u0111\u1ea3o|v\u01b0\u1ee3t bi\u1ec3n|v\u1ec1 \u0111\u1ea5t li\u1ec1n|v\xe0o b\u1edd|qua \u0111\u1ea3o|\u0111i|v\u1ec1|thu\xea"],f)
g.push(C.co(new C.b9t(),A.a(["fishing boat|private boat|hire a boat|small boat|rent a boat"],f),B.Cs,"dao be|small island|sinking",B.BE,"\u0111\u1ea3o b\xe9|\u0111\u1ea3o nh\u1ecf|g\u1eb7p n\u1ea1n|c\xe2u c\xe1|c\xe2u m\u1ef1c",p,p,q,B.aEI,e))
e=A.a(["gi\u1ea5y t\u1edd|c\u0103n c\u01b0\u1edbc|cccd|cmnd|ch\u1ee9ng minh|h\u1ed9 chi\u1ebfu|gi\u1ea5y khai sinh","t\xe0u|v\xe9|c\u1ea7n|mang|ra \u0111\u1ea3o|gi\u1ea5y t\u1edd g\xec"],f)
g.push(C.co(p,A.a(["id|id card|passport|papers|documents","ferry|boat|ticket|need|bring|board"],f),B.aO,"lost|stolen|stamp|permit",B.aU,"m\u1ea5t|qu\xean|con d\u1ea5u|\u0111\xf3ng d\u1ea5u|bi\xean ph\xf2ng|gi\u1ea5y ph\xe9p",B.aDE,p,m,B.aCO,e))
e=A.a(["\u0111\u1ea3o b\xe9|\u0111\u1ea3o nh\u1ecf|an b\xecnh","b\u1eb1ng g\xec|c\xe1ch n\xe0o|ki\u1ec3u g\xec|ca n\xf4|t\xe0u|thuy\u1ec1n|qua|sang|ra|\u0111i ki\u1ec3u g\xec|\u0111i th\u1ebf n\xe0o|\u0111i nh\u01b0 th\u1ebf n\xe0o|\u0111i sao|l\xe0m sao|m\u1ea5y gi\u1edd|gi\u1edd|\u0111\u01b0\u1eddng \u0111i|bao xa|c\xe1ch"],f)
g.push(C.co(p,A.a([n,"how do i get|how to get|get to|boat|boats|speedboat|ferry|go to|how far|way to|reach"],f),B.aO,"tour|hotel|homestay|room|eat|restaurant|snorkel|stay|sleep",B.aU,"tour|ph\xf2ng|homestay|kh\xe1ch s\u1ea1n|qu\xe1n|\u0103n|ng\u1ee7|l\u1eb7n|n\xfai l\u1eeda|h\xecnh th\xe0nh|ch\u1ed7 \u1edf",p,new C.b9u(),p,p,e))
e=A.a(["\u0111\u1ea3o b\xe9|\u0111\u1ea3o nh\u1ecf","ng\u1ee7 l\u1ea1i|qua \u0111\xeam|\u1edf l\u1ea1i"],f)
g.push(C.co(p,A.a([n,"overnight|sleep|stay the night"],f),B.aO,"",B.aU,"",p,new C.b9v(),p,p,e))
e=A.a(["\u0111\u1ea3o b\xe9|\u0111\u1ea3o nh\u1ecf","s\xe1ng \u0111i|bao l\xe2u|m\u1ea5y ti\u1ebfng|m\u1ea5y gi\u1edd l\xe0 \u0111\u1ee7|\u0111\u1ee7|n\u1eeda ng\xe0y|trong ng\xe0y|\u0111i v\u1ec1"],f)
g.push(C.co(p,A.a([n,"how long|how many hours|half a day|enough|day trip"],f),B.ac9,"boat|get to",B.aje,"ca n\xf4|t\xe0u|qua|sang|ra",p,p,"/sight/sight_daobe",B.aMZ,e))
e=A.a(["ca n\xf4|t\xe0u|thuy\u1ec1n|\u0111\u1ea3o b\xe9|\xe1o phao","an to\xe0n|nguy hi\u1ec3m|\xe1o phao|s\u1ee3"],f)
g.push(C.co(new C.b9w(),A.a(["boat|boats|ferry|speedboat|life jacket|life jackets","safe|safety|dangerous|life jacket|life jackets|scared"],f),B.ao8,"swim|snorkel",B.aea,"l\u1eb7n|b\u01a1i",B.aMs,p,q,B.aGr,e))
e=A.a(["\u0111\u1eb7t ph\xf2ng|gi\u1eef ph\xf2ng|gi\u1eef ch\u1ed7|\u0111\u1eb7t ch\u1ed7|\u0111\u1eb7t b\xe0n|\u0111\u1eb7t tour|\u0111\u1eb7t xe|book|booking","app|online|tr\u1ef1c tuy\u1ebfn|qua m\u1ea1ng|th\u1ebf n\xe0o|l\xe0m sao|c\xe1ch|\u0111\u01b0\u1ee3c kh\xf4ng|\u1edf \u0111\xe2y"],f)
g.push(C.co(p,A.a(["book|booking|reserve|reservation","app|online|how|here|in the app"],f),B.Bs,"ferry|boat|ticket",B.Ck,"v\xe9 t\xe0u|v\xe9",B.aAQ,p,l,B.aMT,e))
e=A.a(["thanh to\xe1n|tr\u1ea3 ti\u1ec1n|chuy\u1ec3n ti\u1ec1n|momo|v\xed \u0111i\u1ec7n t\u1eed","app|trong app|qua app|\u1edf \u0111\xe2y|online"],f)
g.push(C.co(p,A.a(["pay|payment|payments","app|in the app|online|here"],f),B.aO,"who pays",B.aU,"ai tr\u1ea3 ti\u1ec1n|chia ti\u1ec1n",B.aJo,p,l,B.aLk,e))
e=A.a(["\u0111\u1ed3 chay|\u0103n chay|qu\xe1n chay|c\u01a1m chay|m\xf3n chay|ng\u01b0\u1eddi \u0103n chay"],f)
g.push(C.hK(B.aL_,B.aI5,p,A.a(["vegetarian|vegan|halal|gluten free"],f),"","",k,e))
e=A.a(["h\u1ea3i s\u1ea3n|t\xf4m h\xf9m|t\xf4m|cua|m\u1ef1c|\u1ed1c|c\xe1|nhum","kg|k\xfd|1kg|1 k\xfd|c\xe2n|m\u1ed9t k\xfd|m\u1ed9t kg"],f)
g.push(C.hK(B.aNo,B.aNu,p,A.a(["seafood|lobster|crab|squid|fish|snails","kilo|kg|per kilo|weight"],f),"","l\xean t\xe0u|kh\xf4|h\xe0nh l\xfd",k,e))
e=A.a(["m\xf3n ngon|m\xf3n \u0111\u1eb7c s\u1ea3n|m\xf3n g\xec|m\xf3n n\xe0o|n\xean th\u1eed|th\u1eed m\xf3n|\u0111\u1eb7c s\u1ea3n n\xean th\u1eed|\u0111\u1eb7c s\u1ea3n \u0103n|\u0103n m\xf3n"],f)
g.push(C.co(p,A.a(["dish|dishes|local food|what food|must try|should i try|specialty food|try"],f),B.arC,"buy|take home",B.anV,"mua|qu\xe0|mang v\u1ec1",B.aLm,p,k,B.aDN,e))
e=A.a(["h\u1ea3i s\u1ea3n|c\xe1|t\xf4m|m\u1ef1c|cua|gh\u1eb9|\u1ed1c|nhum|rau","mua","\u1edf \u0111\xe2u|ch\u1ed7 n\xe0o|t\u01b0\u01a1i|s\u1ed1ng|ch\u1ee3"],f)
g.push(C.co(p,A.a(["seafood|fish|squid|shrimp|crab","buy","where|fresh|market"],f),B.aO,"dried",B.aU,"kh\xf4|v\u1ecf \u1ed1c|l\xe0m qu\xe0",p,new C.b9x(),p,p,e))
e=A.a(["\xf4 t\xf4|xe h\u01a1i|xe 4 ch\u1ed7|xe 7 ch\u1ed7|xe 16 ch\u1ed7","thu\xea|c\xf3|\u0111i"],f)
g.push(C.hK(B.aHN,B.aB1,p,A.a(["car|cars|van","rent|hire|rental"],f),"park|ferry|electric","l\xean t\xe0u|g\u1eedi|\u0111\u1eadu|\u0111\u1ed7|mang|ph\xe0",j,e))
e=A.a(["\u0111i m\u1ed9t m\xecnh|du l\u1ecbch m\u1ed9t m\xecnh|solo|\u0111i 1 m\xecnh|1 m\xecnh|m\u1ed9t m\xecnh|ph\u01b0\u1ee3t m\u1ed9t m\xecnh|con g\xe1i \u0111i"],f)
g.push(C.co(p,A.a(["alone|solo|by myself"],f),B.aln,"room|single",B.abZ,"ph\xf2ng|ng\u1ee7",p,p,m,B.aFy,e))
e=A.a(["taxi|grab|xe \xf4m|xe c\xf4ng ngh\u1ec7|xe \u0111\u01b0a \u0111\xf3n"],f)
g.push(C.co(p,A.a(["taxi|taxis|grab|uber|cab"],f),B.BB,"",B.uf,"s\xe2n bay|chu lai|qu\u1ea3ng ng\xe3i",B.aAE,p,j,B.aGx,e))
e=A.a(["v\xf2ng \u0111\u1ea3o|v\xf2ng quanh \u0111\u1ea3o|quanh \u0111\u1ea3o|h\u1ebft \u0111\u1ea3o|m\u1ed9t v\xf2ng \u0111\u1ea3o|ch\u1ea1y quanh","bao l\xe2u|m\u1ea5y ti\u1ebfng|m\u1ea5y km|bao nhi\xeau km|bao xa|m\u1ea5t|h\u1ebft|d\xe0i"],f)
g.push(C.co(p,A.a(["around the island|round the island|whole island|loop|coast road","how long|how far|how many km|drive|ride|hours"],f),B.aO,"tour|cost|price",B.aU,"tour|gi\xe1|ti\u1ec1n",p,new C.b9y(),p,p,e))
e=A.a(["b\u1eb1ng l\xe1i|gi\u1ea5y ph\xe9p l\xe1i xe|gi\u1ea5y ph\xe9p l\xe1i|gplx|b\u1eb1ng l\xe1i xe|kh\xf4ng c\xf3 b\u1eb1ng|c\u1ea7n b\u1eb1ng|c\xf3 b\u1eb1ng"],f)
g.push(C.co(p,A.a(["license|licence|driving license|driving licence|driver s license"],f),B.BB,"",B.uf,"",p,p,j,B.aDD,e))
e=A.a(["xe \u0111\u1ea1p"],f)
g.push(C.hK(B.aJW,B.aGC,p,A.a(["bicycle|bicycles|cycling|push bike"],f),"on the ferry","l\xean t\xe0u",j,e))
e=A.a(["ng\u01b0\u1eddi l\u1edbn tu\u1ed5i|l\u1edbn tu\u1ed5i|ng\u01b0\u1eddi gi\xe0|\xf4ng b\xe0|\xf4ng n\u1ed9i|\xf4ng ngo\u1ea1i|b\xe0 n\u1ed9i|b\xe0 ngo\u1ea1i|70 tu\u1ed5i|60 tu\u1ed5i|65 tu\u1ed5i|75 tu\u1ed5i|80 tu\u1ed5i|b\u1ed1 m\u1eb9|ba m\u1eb9|cha m\u1eb9|cao tu\u1ed5i|cha m\u1eb9 gi\xe0|xe l\u0103n|kh\xf3 \u0111i l\u1ea1i|\u0111i l\u1ea1i kh\xf3|ch\xe2n y\u1ebfu"],f)
g.push(C.co(p,A.a(["elderly|older people|grandparents|wheelchair|seniors|cannot walk far"],f),B.ad2,"",B.acS,"",B.aGj,p,j,B.aGb,e))
e=A.a(["t\u1eafm|b\u01a1i|t\u1eafm bi\u1ec3n|b\xe3i t\u1eafm|b\xe3i bi\u1ec3n","\u1edf \u0111\xe2u|ch\u1ed7 n\xe0o|\u0111\xe2u|b\xe3i n\xe0o|\u0111\u01b0\u1ee3c|bi\u1ec3n|b\xe3i|\u0111\u1eb9p|an to\xe0n"],f)
g.push(C.co(p,A.a(["swim|swimming|beach|beaches","where|best|good|safe|can i|which|nice"],f),B.akl,"",B.aow,"n\u01b0\u1edbc ng\u1ecdt|nh\xe0 t\u1eafm|t\u1eafm n\u1eafng|\u0111\u1ed3 b\u01a1i|mua",B.aAd,p,"/sight/sight_baihang",B.aCp,e))
g.push(C.Ka("",p,new A.dO("",B.Cu,B.afn),D.p,"",B.Cn,B.akJ,B.Cx,D.p,"",p,B.ax,p,"/home",p))
e=A.a(["ng\u01b0\u1eddi d\xe2n|d\xe2n \u0111\u1ea3o|d\xe2n \u1edf \u0111\xe2y|\u0111\xe0n \xf4ng|ph\u1ee5 n\u1eef|ng\u01b0\u1eddi \u1edf \u0111\xe2y|b\xe0 con|d\xe2n l\xfd s\u01a1n|ng\u01b0\u1eddi l\xfd s\u01a1n|d\xe2n","l\xe0m ngh\u1ec1|ngh\u1ec1 g\xec|s\u1ed1ng b\u1eb1ng|l\xe0m g\xec|ngh\u1ec1"],f)
g.push(C.co(p,A.a(["people|locals|islanders|residents","do for a living|jobs|job|work|live on"],f),B.akC,"",B.af1,"",p,p,"/listen/story_hanhtoi",B.aNm,e))
e=A.a(["bu\u1ed5i t\u1ed1i|t\u1ed1i|ban \u0111\xeam|\u0111\xeam|v\u1ec1 \u0111\xeam","ch\u01a1i|ch\u01a1i g\xec|vui|l\xe0m g\xec|\u0111i \u0111\xe2u|c\xf3 g\xec|bar|karaoke"],f)
g.push(C.co(p,A.a(["at night|evening|nightlife|bar|bars|karaoke|tonight","do|fun|go|what|any|where"],f),B.aO,"eat|stay|sleep|room|ferry|dinner",B.aU,"ph\xf2ng|ng\u1ee7|t\xe0u|ng\xe0y 1 \u0111\xeam|ng\xe0y 2 \u0111\xeam|\u0103n",p,new C.b9z(),p,p,e))
e=A.a(["c\xf9 lao r\xe9|t\xean c\u0169|t\xean g\u1ed1c|t\xean x\u01b0a|t\xean kh\xe1c|t\xean g\u1ecdi","\u0111\u1ea3o|l\xfd s\u01a1n|v\xec sao|t\u1ea1i sao|l\xe0 g\xec|g\u1ecdi|c\xf9 lao r\xe9|c\u0169"],f)
g.push(C.co(p,A.a(["cu lao re|old name|original name|other name"],f),B.aoG,"",B.ap5,o,B.f0,p,"/listen",B.aJZ,e))
e=A.a(["\u0111\u1ea3o|l\xfd s\u01a1n|\u0111\u1ea3o l\u1edbn","r\u1ed9ng bao nhi\xeau|di\u1ec7n t\xedch|r\u1ed9ng|to bao nhi\xeau|l\u1edbn bao nhi\xeau|l\u1edbn c\u1ee1 n\xe0o|bao l\u1edbn|m\u1ea5y km2|to c\u1ee1 n\xe0o"],f)
g.push(C.co(p,A.a(["island|ly son","how big|how large|area|size"],f),B.abn,"dao be|small island|cave|gate",B.a9w,"\u0111\u1ea3o b\xe9|ch\xf9a|hang|c\u1ed5ng|n\xfai",p,p,"/map",B.aBN,e))
e=A.a(["d\xe2n s\u1ed1|bao nhi\xeau d\xe2n|bao nhi\xeau ng\u01b0\u1eddi|m\u1ea5y ng\u01b0\u1eddi|\u0111\xf4ng d\xe2n","\u0111\u1ea3o|l\xfd s\u01a1n|s\u1ed1ng|\u1edf|d\xe2n|d\xe2n s\u1ed1"],f)
g.push(C.co(p,A.a(["population|how many people|people live"],f),B.afG,"dao be|small island|room|boat",B.a7D,"\u0111\u1ea3o b\xe9|\u0111\u1ed9i|ho\xe0ng sa|t\xe0u|ph\xf2ng",B.aBB,p,"/home",B.aAm,e))
e=A.a(["\u0111\u1ea3o|l\xfd s\u01a1n|n\xfai l\u1eeda","h\xecnh th\xe0nh|t\u1eeb \u0111\xe2u m\xe0 c\xf3|sinh ra|bao nhi\xeau n\xfai l\u1eeda|m\u1ea5y n\xfai l\u1eeda|m\u1ea5y ng\u1ecdn|m\u1ea5y ng\u1ecdn n\xfai|bao nhi\xeau ng\u1ecdn|nh\u1eefng n\xfai l\u1eeda|c\xe1c n\xfai l\u1eeda|ng\u0169 h\xe0nh s\u01a1n"],f)
g.push(C.co(p,A.a(["island|volcano|volcanoes|ly son","formed|how many volcanoes|how did|created|born"],f),B.aqX,"thoi loi|gieng tien|hon|to vo|dao be",B.amC,"th\u1edbi l\u1edbi|gi\u1ebfng ti\u1ec1n|h\xf2n|t\xf2 v\xf2|\u0111\u1ea3o b\xe9|ch\xf9a",p,p,"/listen/story_nuilua",B.aNk,e))
for(e=[B.aR1,B.aR_],w=0;w<2;++w){v={}
u=e[w]
v.a=v.b=null
u=u.a
t=u[0]
s=u[1]
v.b=u[2]
v.a=u[3]
u=A.a([t,"n\xe0o|nh\u1eefng|c\xe1c|m\u1ea5y|bao nhi\xeau|danh s\xe1ch|c\xf3 g\xec|\u1edf \u0111\xe2u"],f)
g.push(C.co(p,A.a([s+"|","which|list|what|any|where|how many|are there"],f),B.aO,"",B.aU,"b\u1eadc|b\u1eadc thang|tu\u1ed5i|c\u1ed9t|gian|th\u1edd ai",p,new C.b9c(v),p,p,u))}e=A.a(["m\u1eb7c|m\u1eb7c g\xec|trang ph\u1ee5c|qu\u1ea7n \xe1o|\u0103n m\u1eb7c","ch\xf9a|\u0111\xecnh|\u0111\u1ec1n|l\u0103ng|g\xec|th\u1ebf n\xe0o|mang"],f)
g.push(C.co(p,A.a(["wear|dress|clothes|dress code"],f),B.a7F,"",B.abQ,"",p,p,m,B.aDm,e))
e=A.a(["t\u1ecfi|h\xe0nh|h\xe0nh t\xedm|\u0111\u1eb7c s\u1ea3n|rong bi\u1ec3n|n\u01b0\u1edbc m\u1eafm|h\u1ea3i s\u1ea3n kh\xf4|b\xe1nh \xedt","\u1edf \u0111\xe2u|ch\u1ed7 n\xe0o|\u0111\xe2u|n\u01a1i n\xe0o|mua"],f)
g.push(C.co(p,A.a(["garlic|shallots|souvenirs|gifts|seaweed|fish sauce","where|buy|shop"],f),B.ab4,"what|real|fake|salad|plane",B.ar_,"n\xe0o|g\xec|g\u1ecfi|\u0103n \u1edf|\u0103n t\u1ed1i|m\xf3n|san h\xf4|th\u1eadt|gi\u1ea3|m\xe1y bay|tr\u1ed3ng \u1edf",p,p,i,B.aNM,e))
e=A.a(["t\u1ecfi|h\xe0nh|h\xe0nh t\xedm|rong bi\u1ec3n|n\u01b0\u1edbc m\u1eafm|\u0111\u1eb7c s\u1ea3n|h\u1ea3i s\u1ea3n kh\xf4|m\u1ef1c kh\xf4|b\xe1nh \xedt","gi\xe1|bao nhi\xeau|bao nhi\xeau ti\u1ec1n|m\u1ea5y ti\u1ec1n|\u0111\u1eaft|r\u1ebb"],f)
g.push(C.hK(B.aKH,B.aI7,p,A.a(["garlic|shallots|seaweed","price|how much|cost|expensive"],f),"salad","g\u1ecfi",i,e))
e=A.a(["t\u1ecfi|h\xe0nh","th\u1eadt|gi\u1ea3|ph\xe2n bi\u1ec7t|ch\xednh g\u1ed1c|ch\xednh hi\u1ec7u|nh\u1eadn bi\u1ebft|ngu\u1ed3n g\u1ed1c|x\u1ecbn|chu\u1ea9n"],f)
g.push(C.co(p,A.a(["garlic|shallots","real|fake|genuine|authentic|tell"],f),B.aro,"",B.aq8,"",p,p,i,B.aLc,e))
e=A.a(["t\u1ecfi c\xf4 \u0111\u01a1n|t\u1ecfi m\u1ed9t|t\u1ecfi m\u1ed3 c\xf4i"],f)
g.push(C.co(p,A.a(["lonely garlic|single clove|single clove garlic|solo garlic"],f),B.ue,"price|how much|buy",B.u2,"gi\xe1|bao nhi\xeau|mua \u1edf",p,p,i,B.aCw,e))
e=A.a(["t\u1ecfi|r\u01b0\u1ee3u t\u1ecfi|t\u1ecfi \u0111en","ch\u1eefa|tr\u1ecb|b\u1ec7nh|ch\u1eefa b\u1ec7nh|s\u1ee9c kh\u1ecfe|c\xf4ng d\u1ee5ng|t\xe1c d\u1ee5ng|thu\u1ed1c"],f)
g.push(C.co(p,A.a(["garlic|black garlic","cure|health|medicine|heal|benefits"],f),B.aO,"",B.aU,"",p,p,i,B.aPb,e))
e=A.a(["t\u1ecfi|h\xe0nh|\u0111\u1eb7c s\u1ea3n|n\u01b0\u1edbc m\u1eafm|h\u1ea3i s\u1ea3n|r\u01b0\u1ee3u|m\u1eafm|qu\xe0|rong bi\u1ec3n","m\xe1y bay|x\xe1ch tay|k\xfd g\u1eedi|l\xean t\xe0u|h\xe3ng bay|g\u1eedi v\u1ec1"],f)
g.push(C.co(p,A.a(["garlic|fish sauce|seafood|food|souvenirs","plane|flight|airline|cabin|hand luggage|ferry"],f),B.aO,"",B.aU,"",p,p,i,B.aB5,e))
e=A.a(["t\u1ecfi|h\xe0nh|m\xf9a t\u1ecfi|m\xf9a h\xe0nh","m\xf9a|th\xe1ng m\u1ea5y|khi n\xe0o|thu ho\u1ea1ch|tr\u1ed3ng|v\u1ee5"],f)
g.push(C.co(p,A.a(["garlic|shallots","season|harvest|when|planted|grown"],f),B.adr,"",B.akp,"gi\xe1|mua|ai tr\u1ed3ng",p,p,"/sight/sight_toi",B.aGA,e))
e=A.a(["san h\xf4|v\u1ecf \u1ed1c|sao bi\u1ec3n|\u1ed1c bi\u1ec3n","mua|l\u1ea5y|mang v\u1ec1|nh\u1eb7t|h\xe1i|\u0111em v\u1ec1|qu\xe0|b\u1ebb|ch\u1ea1m|\u0111\u1ea1p|\u0111\u1ee9ng|s\u1edd"],f)
g.push(C.co(p,A.a(["coral|shells|starfish","buy|take|bring home|touch|stand|pick|souvenir"],f),B.aeM,"",B.apY,"",p,p,m,B.aP3,e))
e=A.a(["m\u1ed9 gi\xf3|m\u1ed9 gi\xf3 l\xednh"],f)
g.push(C.co(p,A.a(["wind tomb|wind tombs|windy tomb|windy tombs|empty tomb|empty tombs"],f),B.agd,"where|how far|directions",B.afX,"\u1edf \u0111\xe2u|\u0111\u01b0\u1eddng|bao xa",p,p,"/listen/story_hoangsa",B.aNz,e))
for(e=[B.aQg,B.aQv,B.aPT],w=0;w<3;++w){v={}
u=e[w]
v.a=null
v.a=u.a
r=A.a([u.b,"khi n\xe0o|ng\xe0y n\xe0o|th\xe1ng m\u1ea5y|th\xe1ng n\xe0o|bao gi\u1edd|h\xf4m n\xe0o|l\xfac n\xe0o|m\xf9ng m\u1ea5y|ng\xe0y m\u1ea5y"],f)
g.push(C.co(p,A.a([u.c,"when|what day|what date|which day|which month|date"],f),B.aO,"",B.aU,"",p,new C.b9d(v),p,p,r))}e=A.a(["qu\u1eb9t th\u1ebb|th\u1ebb t\xedn d\u1ee5ng|visa|chuy\u1ec3n kho\u1ea3n|momo|zalopay|thanh to\xe1n|tr\u1ea3 th\u1ebb|v\xed \u0111i\u1ec7n t\u1eed","\u0111\u01b0\u1ee3c kh\xf4ng|c\xf3|kh\xf4ng|b\u1eb1ng|nh\u1eadn|ki\u1ec3u g\xec|th\u1ebf n\xe0o"],f)
g.push(C.co(p,A.a(["credit card|credit cards|pay by card|debit card|visa card|apple pay|card payment","accept|can i|do they|take|pay|use"],f),B.C1,"",B.Cc,"app",p,p,m,B.aCs,e))
e=A.a(["mang g\xec|mang theo|mang theo g\xec|\u0111em g\xec|\u0111em theo|\u0111\u1ed3 g\xec|nh\u1eefng g\xec|chu\u1ea9n b\u1ecb g\xec|chu\u1ea9n b\u1ecb nh\u1eefng g\xec|\u0111\u1ed3 \u0111\u1ea1c","mang|\u0111em|chu\u1ea9n b\u1ecb|\u0111\u1ed3|h\xe0nh trang"],f)
g.push(C.co(p,A.a(["pack|bring|packing","what|list|should|need"],f),B.afV,"garlic|coral|dog|cat|motorbike|take home|on the ferry|on the boat",B.afI,"t\u1ecfi|san h\xf4|ch\xf3|m\xe8o|xe m\xe1y|ch\xf9a|t\xe0u|m\xe1y bay|v\u1ec1 nh\xe0|l\xe0m qu\xe0|mang v\u1ec1",p,p,m,B.aBg,e))
e=A.a(["wifi|wi fi|internet|m\u1ea1ng internet"],f)
g.push(C.pC("Wi-Fi",A.a(["wifi|wi fi|internet"],f),"no internet|without internet|offline","m\u1ea5t m\u1ea1ng|kh\xf4ng c\xf3 m\u1ea1ng",e))
e=A.a(["s\xf3ng \u0111i\u1ec7n tho\u1ea1i|s\xf3ng di \u0111\u1ed9ng|s\xf3ng viettel|viettel|vinaphone|mobifone|c\xf3 s\xf3ng|b\u1eaft s\xf3ng|s\xf3ng y\u1ebfu|4g|5g"],f)
g.push(C.pC("S\xf3ng \u0111i\u1ec7n tho\u1ea1i",A.a(["phone signal|mobile signal|signal|coverage|cell service|reception"],f),"no signal|sim","m\u1ea5t s\xf3ng|sim|mua",e))
e=A.a(["c\xf3 \u0111i\u1ec7n|m\u1ea5t \u0111i\u1ec7n|c\xfap \u0111i\u1ec7n|\u0111i\u1ec7n l\u01b0\u1edbi|\u0111i\u1ec7n \u0111\xf3m|\u0111i\u1ec7n kh\xf4ng|s\u1ea1c pin|\u0111i\u1ec7n 24"],f)
g.push(C.pC("\u0110i\u1ec7n",A.a(["electricity|power cut|power cuts|power outage"],f),"","xe \u0111i\u1ec7n|\u0111i\u1ec7n tho\u1ea1i",e))
e=A.a(["n\u01b0\u1edbc ng\u1ecdt|n\u01b0\u1edbc sinh ho\u1ea1t|n\u01b0\u1edbc m\xe1y|thi\u1ebfu n\u01b0\u1edbc|n\u01b0\u1edbc u\u1ed1ng|n\u01b0\u1edbc s\u1ea1ch|c\xf3 n\u01b0\u1edbc"],f)
g.push(C.pC("Ti\u1ebft ki\u1ec7m n\u01b0\u1edbc ng\u1ecdt",A.a(["fresh water|tap water|drinking water|water shortage|enough water"],f),"","gi\u1ebfng|su\u1ed1i",e))
e=A.a(["r\xe1c|b\u1ecf r\xe1c|v\u1ee9t r\xe1c|\u0111\u1ed5 r\xe1c"],f)
g.push(C.pC("R\xe1c th\u1ea3i",A.a(["trash|garbage|rubbish|litter|waste"],f),"","",e))
e=A.a(["nh\xe0 v\u1ec7 sinh|v\u1ec7 sinh c\xf4ng c\u1ed9ng|toilet|wc|\u0111i v\u1ec7 sinh"],f)
g.push(C.pC("Nh\xe0 v\u1ec7 sinh c\xf4ng c\u1ed9ng",A.a(["toilet|toilets|restroom|bathroom|wc"],f),"","",e))
e=A.a(["n\u01b0\u1edbc cu\u1ed1n|d\xf2ng ch\u1ea3y|cu\u1ed1n ra xa|cu\u1ed1n ra|s\xf3ng cu\u1ed1n|d\xf2ng xa b\u1edd|rip current"],f)
g.push(C.pC("D\xf2ng ch\u1ea3y xa b\u1edd (rip current)",A.a(["rip current|rip currents|pulled out|swept out|strong current"],f),"","",e))
e=A.a(["kem ch\u1ed1ng n\u1eafng|ch\u1ed1ng n\u1eafng|ch\xe1y n\u1eafng"],f)
g.push(C.pC("Ch\u1ed1ng n\u1eafng",A.a(["sunscreen|sun cream|sunburn|sun protection"],f),"","",e))
e=A.a(["gi\xe0y|d\xe9p|gi\xe0y d\xe9p"],f)
g.push(C.pC("Gi\xe0y d\xe9p",A.a(["shoes|footwear|sandals|boots"],f),"","",e))
e=A.a(["ch\u1ee5p \u1ea3nh ng\u01b0\u1eddi|v\u0103n h\xf3a \u0111\u1ecba ph\u01b0\u01a1ng|phong t\u1ee5c|ki\xeang|ki\xeang k\u1ef5|c\u1ea5m k\u1ef5"],f)
g.push(C.pC("T\xf4n tr\u1ecdng v\u0103n h\xf3a \u0111\u1ecba ph\u01b0\u01a1ng",A.a(["customs|local culture|etiquette|taboo"],f),"","",e))
e=A.a(["l\u1eb7n","an to\xe0n|nguy hi\u1ec3m|l\u01b0u \xfd|kh\xf4ng bi\u1ebft b\u01a1i|bi\u1ebft b\u01a1i"],f)
g.push(C.pC("L\u1eb7n ng\u1eafm san h\xf4",A.a(["snorkel|snorkeling|dive|diving","safe|dangerous|safety|cannot swim|can t swim"],f),"","",e))
e=A.a(["\u0111\xf4ng kh\xf4ng|\u0111\xf4ng kh\xe1ch|\u0111\xf4ng ng\u01b0\u1eddi|v\u1eafng|cao \u0111i\u1ec3m|v\u1eafng kh\xe1ch|k\xedn ph\xf2ng"],f)
g.push(C.co(p,A.a(["crowded|busy|peak season|quiet season|high season|low season"],f),B.acu,"",B.abv,"th\xe1ng",p,p,m,B.aHJ,e))
e=A.a(["hi\u1ec7u thu\u1ed1c|nh\xe0 thu\u1ed1c|ti\u1ec7m thu\u1ed1c|qu\u1ea7y thu\u1ed1c|mua thu\u1ed1c"],f)
g.push(C.co(p,A.a(["pharmacy|drugstore|chemist|buy medicine"],f),B.aO,"",B.aU,"say s\xf3ng|say t\xe0u",p,new C.b9e(),p,p,e))
e=A.a(["sim|esim|th\u1ebb c\xe0o|n\u1ea1p th\u1ebb"],f)
g.push(C.hK(B.aDZ,B.aES,p,A.a(["sim|sim card|esim"],f),"","","/map?point=util_post",e))
e=A.a(["flycam|drone|m\xe1y bay kh\xf4ng ng\u01b0\u1eddi l\xe1i|fly cam"],f)
g.push(C.hK(B.aE_,B.aMm,new C.b9f(),A.a(["drone|drones|flycam"],f),"","",p,e))
e=A.a(["c\u1eafm tr\u1ea1i|d\u1ef1ng l\u1ec1u|l\u1ec1u tr\u1ea1i|camping|ng\u1ee7 l\u1ec1u|thu\xea l\u1ec1u|l\u1ec1u"],f)
g.push(C.hK(B.aHA,B.aE9,p,A.a(["camping|camp|camp on the beach|tent"],f),"","",p,e))
e=A.a(["ng\u01b0\u1eddi n\u01b0\u1edbc ngo\xe0i|kh\xe1ch n\u01b0\u1edbc ngo\xe0i|kh\xe1ch t\xe2y|ng\u01b0\u1eddi ngo\u1ea1i qu\u1ed1c|vi\u1ec7t ki\u1ec1u","gi\u1ea5y ph\xe9p|\u0111\u01b0\u1ee3c kh\xf4ng|xin ph\xe9p|th\u1ee7 t\u1ee5c|c\u1ea7n g\xec|v\xe0o \u0111\u01b0\u1ee3c|\u0111i \u0111\u01b0\u1ee3c|c\xf3 \u0111\u01b0\u1ee3c|\u0111\u01b0\u1ee3c ra|\u0111\u01b0\u1ee3c \u0111i"],f)
g.push(C.hK(B.aAe,B.aPl,new C.b9g(),A.a(["foreigner|foreigners|foreign|tourists|visa","permit|permission|allowed|visa|need|special|visit|go|come|travel"],f),"","",p,e))
e=A.a(["1 ng\xe0y|m\u1ed9t ng\xe0y|trong ng\xe0y|\u0111i v\u1ec1 trong ng\xe0y","k\u1ecbp|\u0111\u1ee7|\u0111\u01b0\u1ee3c kh\xf4ng|\u0111i \u0111\u01b0\u1ee3c|c\xf3 n\xean|v\u1ec1 k\u1ecbp"],f)
g.push(C.co(p,A.a(["1 day|one day|day trip|same day","enough|possible|can i|worth|is"],f),B.aol,n,B.ap8,o,B.aEO,p,h,B.aCa,e))
g.push(C.Ka("",p,new A.dO("",D.p,B.amN),D.p,"",D.p,B.al2,p,D.p,"",p,B.ax,C.bQK(),h,p))
e=A.a(["homestay|kh\xe1ch s\u1ea1n|qu\xe1n|nh\xe0 h\xe0ng|c\u01a1 s\u1edf|tour|cho thu\xea xe|d\u1ecbch v\u1ee5|nh\xe0 ngh\u1ec9","\u0111\u0103ng|\u0111\u0103ng k\xfd|\u0111\u0103ng k\xed|h\u1ee3p t\xe1c|\u0111\u01b0a l\xean|\u0111\u01b0a v\xe0o|qu\u1ea3ng c\xe1o|\u0111\u1ed1i t\xe1c|c\u1ee7a t\xf4i|c\u1ee7a m\xecnh|c\u1ee7a em|nh\xe0 t\xf4i|nh\xe0 m\xecnh"],f)
g.push(C.co(p,A.a(["my homestay|my hotel|my restaurant|my business|my shop|list my|partner|advertise"],f),B.amb,"",B.akQ,"\u0111\u1eb7t|g\u1ea7n|t\u1ea1o t\xe0i kho\u1ea3n",p,p,"/partner",B.aEn,e))
e=A.a(["app|\u1ee9ng d\u1ee5ng|web|trang n\xe0y","iphone|ios|android|samsung|m\xe1y t\xednh|laptop|app store|ch play|google play|chplay|c\xe0i|c\xe0i \u0111\u1eb7t|t\u1ea3i \u1edf \u0111\xe2u"],f)
g.push(C.co(p,A.a(["app","iphone|android|ios|app store|google play|install|download|computer"],f),B.BP,"",B.BK,"m\u1ea5t m\u1ea1ng|b\u1ea3n \u0111\u1ed3",p,p,"/help",B.aIJ,e))
e=A.a(["v\u1ecb tr\xed c\u1ee7a t\xf4i|v\u1ecb tr\xed c\u1ee7a m\xecnh|\u0111\u1ecbnh v\u1ecb|gps|v\u1ecb tr\xed hi\u1ec7n t\u1ea1i","kh\xf4ng|sao|b\u1eadt|sai|l\u1ed7i|ch\u01b0a|c\xe1ch|l\xe0m sao"],f)
g.push(C.co(p,A.a(["my location|gps|location","not|wrong|turn on|enable|cannot|allow|find"],f),B.BP,"save|send|share|data",B.BK,"l\u01b0u|g\u1eedi \u0111i|d\u1eef li\u1ec7u",B.aGF,p,"/map",B.aJV,e))
e=A.a(["app|\u1ee9ng d\u1ee5ng|l\xfd s\u01a1n go","thu ph\xed|m\u1ea5t ph\xed|mi\u1ec5n ph\xed|t\u1ed1n ti\u1ec1n|tr\u1ea3 ph\xed|m\u1ea5t ti\u1ec1n|ph\xed"],f)
g.push(C.co(p,A.a(["app","free|cost|pay for|charge|price"],f),B.ae7,"",B.aoj,"thanh to\xe1n",p,p,"/privacy",B.aJd,e))
e=A.a(["app n\xe0y|app c\u1ee7a|\u1ee9ng d\u1ee5ng n\xe0y|l\xfd s\u01a1n go|ai l\xe0m app|ai t\u1ea1o","ai|c\u1ee7a ai|ai l\xe0m|ai t\u1ea1o|l\xe0 g\xec|c\xf4ng ty n\xe0o|\u1edf \u0111\xe2u"],f)
g.push(C.co(p,A.a(["app|lyson go|ly son go","who made|who owns|who runs|what is this"],f),B.aO,"",B.aU,"",p,new C.b9h(),p,p,e))
e=A.a(["b\u1ea1n l\xe0 ai|em l\xe0 ai|m\xe0y l\xe0 ai|b\u1ea1n t\xean g\xec|t\xean b\u1ea1n|ng\u01b0\u1eddi th\u1eadt|robot|chatbot|m\xe1y tr\u1ea3 l\u1eddi|ai tr\u1ea3 l\u1eddi|b\u1ea1n l\xe0 ng\u01b0\u1eddi|tr\xed tu\u1ec7 nh\xe2n t\u1ea1o|chatgpt|tr\u1ee3 l\xfd l\xe0 g\xec|b\u1ea1n bi\u1ebft g\xec|bi\u1ebft nh\u1eefng g\xec|b\u1ea1n gi\xfap \u0111\u01b0\u1ee3c g\xec|b\u1ea1n l\xe0m \u0111\u01b0\u1ee3c g\xec|h\u1ecfi \u0111\u01b0\u1ee3c g\xec"],f)
g.push(C.co(p,A.a(["who are you|real person|human|robot|chatbot|are you ai|bot|your name|what can you do|chatgpt"],f),B.aoH,"",B.aa6,"",B.aKW,p,p,B.aJI,e))
e=A.a(["g\xf3p \xfd|b\xe1o l\u1ed7i|li\xean h\u1ec7 app|li\xean h\u1ec7 admin|g\u1eb7p admin|g\u1eb7p nh\xe2n vi\xean|g\u1eb7p ng\u01b0\u1eddi|ch\u1ee7 app|t\u1ed5ng \u0111\xe0i"],f)
g.push(C.co(p,A.a(["feedback|report a bug|contact the app|talk to a person|human help|admin"],f),B.aO,"",B.aU,"",p,new C.b9i(),p,p,e))
return g},
bSs(d){var w,v,u,t,s,r,q,p,o,n,m,l,k=null,j=D.c.L(d.b," ")
j=A.bv(j,"one day","1 day")
j=A.bv(j,"two days","2 days")
j=A.bv(j,"three days","3 days")
j=A.bv(j,"m\u1ed9t ng\xe0y","1 ng\xe0y")
j=A.bv(j,"hai ng\xe0y","2 ng\xe0y")
w=A.bv(j,"ba ng\xe0y","3 ng\xe0y")
v=A.a7("(\\d+) ?(?:ng\xe0y|ngay|days?|n\\d)",!0,!1,!1).dd(w)
if(v==null)u=k
else{j=v.b[1]
j.toString
u=A.cw(j,k)}j=A.a([],x.V)
for(t=$.ai2(),s=u==null,r=!s,q=0;q<5;++q){p=t[q]
if(!r||p.f===u)j.push(p)}t=j.length===0
if(t)j=$.ai2()
o=A.ca(j,0,A.cP(4,"count",x.S),A.J(j).c)
if(s){j=$.d()
t=j.a===D.b?"2 days and 1 night is about right for the main island and \u0110\u1ea3o B\xe9. With 1 day, do a loop of the main island.":"2 ng\xe0y 1 \u0111\xeam l\xe0 v\u1eeba \u0111\u1ec3 \u0111i c\u1ea3 \u0110\u1ea3o L\u1edbn v\xe0 \u0110\u1ea3o B\xe9. C\xf3 1 ng\xe0y th\xec \u0111i m\u1ed9t v\xf2ng \u0110\u1ea3o L\u1edbn."
n=t
t=j
j=n}else{j=A.j(u)
if(t){t="App ch\u01b0a c\xf3 l\u1ecbch tr\xecnh m\u1eabu "+j+" ng\xe0y. B\u1ea1n c\xf3 th\u1ec3 t\u1ef1 x\u1ebfp \u1edf tab Chuy\u1ebfn \u0111i, ho\u1eb7c xem c\xe1c m\u1eabu n\xe0y:"
j="The app has no sample itinerary for "+j+" days. Plan your own on the Trip tab, or see these:"
r=$.d()
j=r.a===D.b?j:t
t=r}else{t="L\u1ecbch tr\xecnh m\u1eabu "+j+" ng\xe0y trong app:"
r=u===1?"day":"days"
r="Sample itineraries for "+j+" "+r+":"
j=$.d()
if(j.a===D.b)t=r
n=t
t=j
j=n}}r=new A.a0(o,new C.bev(),o.$ti.i("a0<az.E,h>")).L(0,"\n")
m=t.a===D.b
l=m?"Times are only a guide. For the real ferry times, see Ferries.":"Gi\u1edd trong l\u1ecbch tr\xecnh ch\u1ec9 \u0111\u1ec3 tham kh\u1ea3o. Gi\u1edd t\xe0u th\u1eadt xem \u1edf m\u1ee5c L\u1ecbch t\xe0u."
if(m){s=s?2:u
m=u===1?"day":"days"
m=A.a(["Plan "+s+" "+m,"Ferry times today"],x.s)
s=m}else{m=A.a(["L\u1eadp l\u1ecbch "+(s?2:u)+" ng\xe0y","L\u1ecbch t\xe0u h\xf4m nay"],x.s)
s=m}t=t.a===D.b?"itinerary":"l\u1ecbch tr\xecnh"
return new C.bF(j+"\n\n"+r,l,"/itinerary",B.ajz,B.a1,s,t,k,k)},
bi(d,e,f,g,h,i,j,k,l,m,n,o){var w=l==null?n:l
return C.co(null,f,B.aO,h,B.aU,j,null,new C.bc8(m,k,l,n,e,g,i,d),w,null,o)},
bQ1(){var w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d="/listen",a0=null,a1="/sights",a2="/map",a3="/booking?seg=stay",a4="/specialties",a5="/sight/sight_toi",a6="/home",a7="/booking?seg=eat",a8="gi\xe1|bao nhi\xeau",a9="https://vnexpress.net/cam-nang-du-lich-ly-son-4114764.html",b0="\u0111\u1ea3o b\xe9|\u0111\u1ea3o nh\u1ecf|an b\xecnh",b1="dao be|small island",b2="/sight/sight_daobe",b3="/sight/sight_hangcau",b4="/booking?seg=tour",b5="/map?point=shop_market",b6="/handbook",b7="/booking?seg=bike",b8="/booking?seg=tau",b9="/map?point=health_center",c0="/sight/sight_chuahang",c1="/account",c2=x.s,c3=A.a(["khai ph\xe1|khai hoang|l\u1eadp l\xe0ng|l\u1eadp \u0111\u1ea3o|ti\u1ec1n hi\u1ec1n|\xf4ng ti\u1ec1n hi\u1ec1n|b\xe1t hi\u1ec1n|th\u1ea5t t\u1ed9c|\u0111\u1ea7u ti\xean ra \u0111\u1ea3o|ng\u01b0\u1eddi \u0111\u1ea7u ti\xean|d\xf2ng h\u1ecd|13 h\u1ecd|bao nhi\xeau h\u1ecd|m\u1ea5y h\u1ecd"],c2)
c3=C.bi(B.aKp,a0,A.a(["first settled|first settlers|settlers|first people|founded the island|founders|who settled"],c2),B.aqy,"",B.adT,"",B.f0,d,B.aCc,a0,c3)
w=A.a(["nh\xe0 c\u1ed5|nh\xe0 x\u01b0a|nh\xe0 r\u01b0\u1eddng|ng\xf4i nh\xe0 c\u1ed5"],c2)
w=C.bi(B.aI0,a0,A.a(["old house|old houses|ancient house|ancient houses|traditional house|traditional houses"],c2),B.aO,"",B.a9K,"",B.f0,a1,B.aLH,a0,w)
v=A.a(["hang c\xf2"],c2)
v=C.bi(B.aMz,a0,A.a(["hang co"],c2),B.abt,"",B.aom,"",B.f0,a2,B.aKL,a0,v)
u=A.a(["\u0111\u1eb7c khu|l\xe0 huy\u1ec7n|c\xf2n huy\u1ec7n|c\xf2n l\xe0 huy\u1ec7n|l\xean huy\u1ec7n|x\xe3 an v\u0129nh|x\xe3 an h\u1ea3i|x\xe3 an b\xecnh|thu\u1ed9c t\u1ec9nh n\xe0o|thu\u1ed9c x\xe3|thu\u1ed9c huy\u1ec7n|s\xe1p nh\u1eadp"],c2)
u=C.bi(B.aKz,a0,A.a(["special zone|administrative|district|commune|province"],c2),B.aO,"",B.aU,"\u1edf \u0111\xe2u|\u0111\u01b0\u1eddng|c\xf4ng vi\xean|l\u1ecbch s\u1eed",a0,a2,B.aNr,a0,u)
t=A.a(["\u0111\xf4 th\u1ecb lo\u1ea1i|\u0111\xf4 th\u1ecb lo\u1ea1i 3|\u0111\xf4 th\u1ecb lo\u1ea1i iii|l\xean th\xe0nh ph\u1ed1|th\xe0nh ph\u1ed1 ch\u01b0a|l\xe0 th\xe0nh ph\u1ed1|th\u1ecb x\xe3|\u0111\xf4 th\u1ecb"],c2)
t=C.bi(a0,a0,A.a(["is ly son a city|a city|a town|urban"],c2),B.aO,"from|hotel|quang ngai",B.aU,"t\u1eeb th\xe0nh ph\u1ed1|ng\u1ee7|ph\xf2ng|c\xe1ch th\xe0nh ph\u1ed1",a0,a0,B.aEV,"https://lyson.quangngai.gov.vn/tin-da-phuong-tien/cong-bo-quyet-dinh-cong-nhan-dac-khu-ly-son-dat-do-thi-loai-iii.html",t)
s=A.a(["unesco|c\xf4ng vi\xean \u0111\u1ecba ch\u1ea5t|di s\u1ea3n th\u1ebf gi\u1edbi|geopark|c\xf4ng vi\xean \u0111\u1ecba ch\u1ea5t to\xe0n c\u1ea7u"],c2)
s=C.bi(a0,a0,A.a(["unesco|geopark|world heritage"],c2),B.ajk,"",B.akM,"",B.aFf,a1,B.aBm,a0,s)
r=A.a(["bao nhi\xeau kh\xe1ch|l\u01b0\u1ee3ng kh\xe1ch|l\u01b0\u1ee3t kh\xe1ch|kh\xe1ch du l\u1ecbch|du kh\xe1ch|bao nhi\xeau ng\u01b0\u1eddi du l\u1ecbch","n\u0103m|m\u1ed7i n\u0103m|\u0111\u1ea3o|l\xfd s\u01a1n|bao nhi\xeau|l\u01b0\u1ee3ng|l\u01b0\u1ee3t"],c2)
r=C.bi(a0,a0,A.a(["how many tourists|how many visitors|tourists a year|visitors a year|visitors per year|number of tourists"],c2),B.amS,"",B.aj3,"n\u01b0\u1edbc ngo\xe0i|tr\xean t\xe0u|m\u1ed9t t\xe0u|m\u1ed7i t\xe0u",B.pd,a1,B.aMd,a0,r)
q=A.a(["bao nhi\xeau|m\u1ea5y","kh\xe1ch s\u1ea1n|c\u01a1 s\u1edf l\u01b0u tr\xfa|homestay|nh\xe0 ngh\u1ec9|nh\xe0 h\xe0ng|qu\xe1n \u0103n|t\xe0u cao t\u1ed1c|ca n\xf4|chi\u1ebfc t\xe0u","\u0111\u1ea3o|l\xfd s\u01a1n|c\xf3 bao nhi\xeau|c\xf3 m\u1ea5y|t\u1ea5t c\u1ea3"],c2)
q=C.bi(a0,a0,A.a(["how many hotels|how many restaurants|how many ferries|how many boats|how many homestays"],c2),B.aqi,"",B.arK,"ti\u1ec1n|gi\xe1|v\xe9|ph\xfat|ti\u1ebfng|gi\u1edd|\u0111\xeam|ng\u01b0\u1eddi|chuy\u1ebfn",B.pd,a3,B.aNY,a0,q)
p=A.a(["ocop|s\u1ea3n ph\u1ea9m ocop"],c2)
p=C.bi(a0,a0,A.a(["ocop"],c2),B.tX,"",B.ui,"",B.pd,a4,B.aFz,a0,p)
o=A.a(["b\u1edd \u0111\xe1|ru\u1ed9ng b\u1eadc thang|b\u1eadc thang|t\u01b0\u1eddng \u0111\xe1|h\xe0ng r\xe0o \u0111\xe1|b\u1edd r\xe0o \u0111\xe1","ru\u1ed9ng|\u0111\xe1|\u0111\u1ea3o|l\xfd s\u01a1n|l\xe0 g\xec|\u1edf \u0111\xe2u"],c2)
o=C.bi(a0,a0,A.a(["stone wall|stone walls|terraced|terraces"],c2),B.aO,"",B.aU,"ch\xf9a hang|c\u1ed5ng|bao nhi\xeau b\u1eadc|th\u1edbi l\u1edbi",a0,a5,B.aLx,"https://baovanhoa.vn/bo-da-nui-lua-tao-nen-nhung-thua-ruong-bac-thang-doc-dao-o-ly-son-269958.html",o)
n=A.a(["ng\u1eadp|l\u1ee5t|l\u0169|m\u01b0a l\u0169|tr\u1eadn ng\u1eadp","\u0111\u1ea3o|l\xfd s\u01a1n|c\xf3|kh\xf4ng|b\u1ecb|l\u1ecbch s\u1eed|khi n\xe0o|\u0111\u01b0\u1eddng"],c2)
n=C.bi(a0,a0,A.a(["flood|floods|flooding|flooded"],c2),B.ajm,"",B.arx,"",a0,a0,B.aLG,"https://baovanhoa.vn/ly-son-khan-truong-khac-phuc-hau-qua-tran-ngap-lich-su.html",n)
m=A.a(["b\xe3o|\xe1p th\u1ea5p|si\xeau b\xe3o","\u0111\u1ea3o|l\xfd s\u01a1n|c\xf3|kh\xf4ng|v\xe0o|m\xf9a|th\xe1ng|khi n\xe0o|th\xec sao|l\xe0m g\xec"],c2)
m=C.bi(a0,new C.bbO(),A.a(["typhoon|typhoons|storm|storms|hurricane","ly son|island|season|when|are there|what if|do i|do they"],c2),B.aga,"",B.adL,"bi\u1ec3n \u0111\u1ed9ng",a0,a6,B.aLQ,a0,m)
l=A.a(["c\u1ea7u ng\u01b0|l\u1ec5 c\u1ea7u ng\u01b0|xu\u1ed1ng ngh\u1ec1|l\u1ec5 xu\u1ed1ng ngh\u1ec1|c\xfang c\xe1 \xf4ng|l\u1ec5 c\xe1 \xf4ng|l\u1ec5 t\u1ea1 \u01a1n"],c2)
l=C.bi(a0,a0,A.a(["whale festival|fishing ceremony|fishermen ceremony|cau ngu"],c2),B.afF,"",B.amZ,"",B.f0,a1,B.aMe,a0,l)
k=A.a(["t\u1ecfi","v\xec sao|t\u1ea1i sao|ngon|n\u1ed5i ti\u1ebfng|kh\xe1c g\xec|\u0111\u1eb7c bi\u1ec7t|c\xf3 g\xec \u0111\u1eb7c bi\u1ec7t"],c2)
k=C.bi(B.Mf,a0,A.a(["garlic","why|famous|special|different|so good"],c2),B.ue,"buy|where|price|black|wine|lonely|salad",B.u2,"mua|\u1edf \u0111\xe2u|gi\xe1|c\xf4 \u0111\u01a1n|\u0111en|r\u01b0\u1ee3u|g\u1ecfi|c\xe1ch tr\u1ed3ng|tr\u1ed3ng",B.f0,a4,B.aOM,a0,k)
j=A.a(["tr\u1ed3ng t\u1ecfi|c\xe1ch tr\u1ed3ng|t\u1ecfi tr\u1ed3ng th\u1ebf n\xe0o|tr\u1ed3ng t\u1ecfi th\u1ebf n\xe0o","t\u1ecfi|sao|th\u1ebf n\xe0o|c\xe1ch|nh\u01b0 th\u1ebf n\xe0o|ra sao"],c2)
j=A.a([c3,w,v,u,t,s,r,q,p,o,n,m,l,k,C.bi(a0,a0,A.a(["grow garlic|how is garlic grown|garlic grown|plant garlic","how|sand|soil|garlic"],c2),B.ae8,"when",B.apt,"th\xe1ng m\u1ea5y|khi n\xe0o|m\xf9a n\xe0o",a0,a5,B.aEm,a0,j)],x.b)
for(c3=[B.aPE,B.aPF,B.aPW,B.aQ0],i=0;i<4;++i){w={}
v=c3[i]
w.a=null
w.a=v.a
u=A.a([v.b],c2)
j.push(C.co(a0,A.a([v.c],c2),B.aO,"salad|restaurant|buy|where|price|how much|cure|health|plane|when|real",B.aU,"g\u1ecfi|ch\u1ea3|qu\xe1n|mua|\u1edf \u0111\xe2u|gi\xe1|bao nhi\xeau|ch\u1eefa|tr\u1ecb|b\u1ec7nh|m\xe1y bay|th\xe1ng m\u1ea5y|khi n\xe0o|m\xf9a|th\u1eadt|gi\u1ea3|c\xf4ng d\u1ee5ng|t\xe1c d\u1ee5ng",a0,new C.bbP(w),a0,a0,u))}c3=A.a(["h\u1ea3i s\u1ea3n kh\xf4|c\xe1 kh\xf4|m\u1ef1c kh\xf4|t\xf4m kh\xf4","c\xf3|b\xe1n|kh\xf4ng|lo\u1ea1i|g\xec"],c2)
j.push(C.bi(a0,a0,A.a(["dried seafood|dried squid|dried fish","have|sell|any|is there|what"],c2),B.ajn,"",B.apv,"gi\xe1|bao nhi\xeau|m\xe1y bay",a0,a4,B.aHI,a0,c3))
c3=A.a(["cua hu\u1ef3nh \u0111\u1ebf","l\xe0 g\xec|l\xe0 con g\xec|con g\xec|m\xf9a|th\xe1ng m\u1ea5y|khi n\xe0o|c\xf3 g\xec|ngon|th\u1ebf n\xe0o|cua hu\u1ef3nh \u0111\u1ebf"],c2)
j.push(C.bi(a0,a0,A.a(["huynh de crab|king crab|emperor crab|spanner crab|red frog crab"],c2),B.oe,"where|restaurant|price|how much",B.u0,"\u1edf \u0111\xe2u|qu\xe1n|gi\xe1|bao nhi\xeau|kg|nh\xe0 h\xe0ng",B.aLD,a7,B.aB_,a0,c3))
c3=A.a(["cua hu\u1ef3nh \u0111\u1ebf|t\xf4m h\xf9m","gi\xe1|bao nhi\xeau|bao nhi\xeau ti\u1ec1n|m\u1ea5y ti\u1ec1n|\u0111\u1eaft"],c2)
j.push(C.hK(B.aHs,B.aOc,a0,A.a(["lobster|huynh de crab|king crab","price|how much|cost"],c2),"","",a7,c3))
c3=A.a(["g\u1ecfi t\u1ecfi|g\u1ecfi t\u1ecfi non|g\u1ecfi rong bi\u1ec3n","l\xe0 g\xec|l\xe0 m\xf3n g\xec|l\xe0m t\u1eeb|l\xe0m b\u1eb1ng|th\u1ebf n\xe0o|c\xf3 g\xec"],c2)
j.push(C.bi(a0,a0,A.a(["garlic salad|garlic shoot salad|seaweed salad","what|made"],c2),B.oe,"",B.acA,"",B.aAI,a7,B.aGw,a0,c3))
c3=A.a(["\u1ed1c c\u1eeb|\u1ed1c t\u01b0\u1ee3ng|c\xe1 t\xe0 ma|ch\u1ea3 c\xe1|d\u01b0a h\u1ea5u|d\u01b0a h\u1ea5u h\u1eafc m\u1ef9 nh\xe2n|h\u1eafc m\u1ef9 nh\xe2n|m\xf3n l\u1ea1"],c2)
j.push(C.bi(a0,a0,A.a(["watermelon|fish cake|fish cakes|sea snails to try"],c2),B.oe,"",B.u0,a8,a0,a7,B.aGq,a9,c3))
c3=A.a([b0,"\u0103n|\u0103n g\xec|g\xec \u0103n|c\xf3 g\xec \u0103n|\u0103n u\u1ed1ng|qu\xe1n \u0103n|\u0103n tr\u01b0a|\u0111\u1ed3 \u0103n|m\xf3n g\xec|nh\xe0 h\xe0ng"],c2)
j.push(C.bi(B.v3,a0,A.a([b1,"eat|food|lunch|restaurant|restaurants"],c2),B.aeQ,"hotel|stay|room|tour",B.ao5,"ng\u1ee7|ph\xf2ng|homestay|tour",a0,b2,B.aHS,a0,c3))
c3=A.a([b0,"thu\xea xe|xe \u0111i\u1ec7n|tuk tuk|xe \xf4m|xe m\xe1y|\u0111i l\u1ea1i|\u0111i b\u1eb1ng xe g\xec|c\xf3 xe"],c2)
j.push(C.bi(B.v3,a0,A.a([b1,"motorbike|electric cart|tuk tuk|scooter|get around|rent a bike"],c2),B.ao4,"",B.anW,"",B.v2,b2,B.aHP,a9,c3))
c3=A.a(["t\u1eafm n\u01b0\u1edbc ng\u1ecdt \u1edf \u0111\u1ea3o b\xe9|t\u1eafm n\u01b0\u1edbc ng\u1ecdt \u0111\u1ea3o b\xe9|n\u01b0\u1edbc ng\u1ecdt \u1edf \u0111\u1ea3o b\xe9|t\u1eafm n\u01b0\u1edbc ng\u1ecdt|t\u1eafm tr\xe1ng|tr\xe1ng n\u01b0\u1edbc ng\u1ecdt|ch\u1ed7 thay \u0111\u1ed3|ph\xf2ng thay \u0111\u1ed3|thay \u0111\u1ed3|nh\xe0 t\u1eafm|thu\xea \u0111\u1ed3 l\u1eb7n|\u0111\u1ed3 l\u1eb7n|k\xednh l\u1eb7n|thu\xea k\xednh l\u1eb7n"],c2)
j.push(C.bi(a0,a0,A.a(["shower|showers|changing room|change clothes|snorkel gear|rent a mask|snorkeling gear"],c2),B.apQ,"hotel|homestay|room with",B.arF,"homestay|kh\xe1ch s\u1ea1n|ph\xf2ng ng\u1ee7",B.v2,b2,B.aAH,a9,c3))
c3=A.a(["c\u1ea7u t\xecnh y\xeau|c\u1ea7u g\u1ed7 t\xecnh y\xeau"],c2)
j.push(C.bi(B.v3,a0,A.a(["love bridge|bridge of love"],c2),B.apg,"",B.aac,"",B.v2,b2,B.aG_,a9,c3))
c3=A.a(["kayak|ch\xe8o kayak|sup|ch\xe8o sup|v\xe1n ch\xe8o|ch\xe8o thuy\u1ec1n"],c2)
j.push(C.bi(a0,a0,A.a(["kayak|kayaking|sup|paddle board|paddleboard|paddling|stand up paddle"],c2),B.ar2,"",B.ajo,"ng\u1ee7",a0,b3,B.aEC,a9,c3))
c3=A.a(["c\xe2u c\xe1 t\u1eeb b\u1edd|c\xe2u m\u1ef1c \u0111\xeam|c\xe2u m\u1ef1c|c\xe2u c\xe1 \u0111\xeam|c\xe2u \u0111\xeam|\u0111\xe1nh l\u01b0\u1edbi|k\xe9o l\u01b0\u1edbi|g\u1ee1 l\u01b0\u1edbi|b\u1eaft cua|soi cua|b\u1eaft \u1ed1c|l\xe0m ng\u01b0 d\xe2n|tr\u1ea3i nghi\u1ec7m ng\u01b0 d\xe2n|tr\u1ea3i nghi\u1ec7m ngh\u1ec1 bi\u1ec3n","\u0111\xeam|ban \u0111\xeam|kh\xf4ng|\u0111i|tour|tr\u1ea3i nghi\u1ec7m|\u1edf \u0111\xe2u|c\xf3|v\u1edbi|ng\u01b0 d\xe2n|\u0111\u01b0\u1ee3c"],c2)
j.push(C.bi(a0,a0,A.a(["squid fishing|night fishing|fishing trip|crab hunting|with fishermen|go fishing|can i fish|fish from|fishing with locals"],c2),B.abw,"",B.adD,a8,a0,b4,B.aDg,"https://baovanhoa.vn/ngu-dan-ly-son-lam-du-lich-tu-chinh-nghe-bien-271588.html",c3))
c3=A.a(["ng\u1eafm sao|xem sao|d\u1ea3i ng\xe2n h\xe0|ng\xe2n h\xe0|ch\u1ee5p sao|s\u0103n sao"],c2)
j.push(C.bi(a0,a0,A.a(["stars|stargazing|milky way|see stars"],c2),B.afU,"hotel|rating|review",B.aiU,"kh\xe1ch s\u1ea1n|m\u1ea5y sao|\u0111\xe1nh gi\xe1",a0,a6,B.aPt,a0,c3))
c3=A.a(["c\xe1 heo|xem c\xe1 heo","xem|th\u1ea5y|c\xf3|kh\xf4ng|\u1edf \u0111\xe2u|ng\u1eafm|bi\u1ec3n"],c2)
j.push(C.bi(a0,a0,A.a(["dolphin|dolphins"],c2),B.aoI,"skeleton|temple",B.acx,"l\u0103ng|x\u01b0\u01a1ng|b\u1ed9 x\u01b0\u01a1ng|th\u1edd",a0,"/sight/sight_langtan",B.aMg,"https://baovanhoa.vn/dan-ca-heo-hon-10-con-bat-ngo-ghe-tham-gan-cang-ben-dinh-ly-son-256751.html",c3))
c3=A.a(["c\xe1 m\u1eadp"],c2)
j.push(C.bi(a0,a0,A.a(["shark|sharks"],c2),B.BF,"",B.BA,"",a0,"/sight/sight_baihang",B.aGH,a0,c3))
c3=A.a(["r\xeau|r\xeau xanh|m\xf9a r\xeau|b\xe3i r\xeau|th\u1ea3m r\xeau"],c2)
j.push(C.bi(B.aGt,a0,A.a(["moss|green moss|algae"],c2),B.al9,"",B.ald,"",a0,b3,B.aKO,a9,c3))
c3=A.a(["\u0111i b\u1ed9|cu\u1ed1c b\u1ed9|ch\u1ea1y b\u1ed9|trekking|d\u1ea1o b\u1ed9","quanh \u0111\u1ea3o|v\xf2ng \u0111\u1ea3o|h\u1ebft \u0111\u1ea3o|\u0111\u01b0\u1ee3c kh\xf4ng|\u0111\u1ea3o|xa kh\xf4ng|\u1edf \u0111\xe2u"],c2)
j.push(C.bi(a0,a0,A.a(["walk|walking|hike|hiking|jogging|run","around the island|island|possible|can i|where"],c2),B.aqm,"dao be|small island|walking street|cave|from",B.aoz,"ph\u1ed1 \u0111i b\u1ed9|\u0111\u1ea3o b\xe9|ch\xf9a|hang|c\u1ea3ng|l\u1eb7n",a0,a2,B.aHQ,a0,c3))
c3=A.a(["ch\u1ee3 \u0111\xeam|ph\u1ed1 \u0111i b\u1ed9|ph\u1ed1 \u1ea9m th\u1ef1c"],c2)
j.push(C.bi(a0,a0,A.a(["night market|walking street|food street"],c2),B.ajd,"",B.aeE,"",B.aC5,b5,B.aBb,a0,c3))
c3=A.a(["si\xeau th\u1ecb|c\u1eeda h\xe0ng ti\u1ec7n l\u1ee3i|ti\u1ec7n l\u1ee3i|t\u1ea1p h\xf3a|b\xe1ch h\xf3a|mua n\u01b0\u1edbc su\u1ed1i|n\u01b0\u1edbc su\u1ed1i|n\u01b0\u1edbc \u0111\xf3ng chai|mua \u0111\u1ed3 \u0103n v\u1eb7t|\u0111\u1ed3 \u0103n v\u1eb7t|b\xe1nh m\xec|\xe1o m\u01b0a|\u0111\u1ed3 b\u01a1i|mua kem|mua d\xe9p|mua n\xf3n|mua m\u0169|t\xe3|b\u1ec9m|mua s\u1eefa"],c2)
j.push(C.bi(a0,a0,A.a(["supermarket|convenience store|minimart|grocery|groceries|bottled water|bakery|raincoat|swimsuit|diapers|snacks"],c2),B.aeU,"",B.ajx,"gi\xe1",a0,b5,B.aEt,a0,c3))
c3=A.a(["\u1ed5 c\u1eafm|\u1ed5 \u0111i\u1ec7n|ph\xedch c\u1eafm|220v|\u0111i\u1ec7n \xe1p|m\xe1y s\u1ea5y|s\u1ea5y t\xf3c|bao nhi\xeau v\xf4n|bao nhi\xeau volt"],c2)
j.push(C.bi(a0,a0,A.a(["plug|plugs|socket|sockets|outlet|adapter|voltage|volts|hair dryer"],c2),B.apV,"",B.acE,"",a0,b6,B.aHc,a0,c3))
c3=A.a(["s\u1ea1c xe \u0111i\u1ec7n|tr\u1ea1m s\u1ea1c|s\u1ea1c \xf4 t\xf4|s\u1ea1c vinfast|s\u1ea1c xe"],c2)
j.push(C.bi(a0,a0,A.a(["charging station|charge my electric|ev charger"],c2),B.BV,"",B.BR,"",a0,b7,B.aOp,a0,c3))
c3=A.a(["u\u1ed1ng n\u01b0\u1edbc m\xe1y|n\u01b0\u1edbc m\xe1y u\u1ed1ng|n\u01b0\u1edbc u\u1ed1ng \u0111\u01b0\u1ee3c|u\u1ed1ng \u0111\u01b0\u1ee3c kh\xf4ng|n\u01b0\u1edbc gi\u1ebfng u\u1ed1ng|n\u01b0\u1edbc c\xf3 u\u1ed1ng"],c2)
j.push(C.bi(a0,a0,A.a(["water safe to drink|drink the water|drink tap water|safe to drink|tap water safe"],c2),B.apC,"",B.anD,"r\u01b0\u1ee3u|bia|thu\u1ed1c",a0,b6,B.aMr,a0,c3))
c3=A.a(["gi\u1eb7t \u1ee7i|gi\u1eb7t \u0111\u1ed3|gi\u1eb7t l\xe0|ti\u1ec7m gi\u1eb7t|gi\u1eb7t qu\u1ea7n \xe1o|gi\u1eb7t s\u1ea5y"],c2)
j.push(C.hK(B.aFw,B.aJe,a0,A.a(["laundry|wash my clothes|washing clothes"],c2),"","",a3,c3))
for(c3=[B.aQ2,B.aPS,B.aQ3,B.aPI,B.aQd,B.aQm],i=0;i<6;++i){w=c3[i]
v=A.a([w.b],c2)
j.push(C.hK(w.a,B.Md,a0,A.a([w.c],c2),"hotel|hotels|homestay|homestays|stay","homestay|kh\xe1ch s\u1ea1n|ph\xf2ng n\xe0o|resort|ch\u1ed7 \u1edf",a0,v))}c3=A.a(["nh\u1eadn ph\xf2ng|tr\u1ea3 ph\xf2ng|check in|checkin|check out|checkout|tr\u1ea3 ph\xf2ng mu\u1ed9n|nh\u1eadn ph\xf2ng s\u1edbm","m\u1ea5y gi\u1edd|s\u1edbm|mu\u1ed9n|tr\u1ec5|gi\u1edd n\xe0o|l\xfac n\xe0o|\u0111\u01b0\u1ee3c kh\xf4ng|gi\u1edd|g\u1eedi \u0111\u1ed3|g\u1eedi h\xe0nh l\xfd"],c2)
j.push(C.bi(a0,a0,A.a(["check in|check out|checkin|checkout","room|hotel|homestay|late|early|what time|when"],c2),B.Bu,"ferry|boat|ticket|port",B.BU,"t\xe0u|v\xe9|\u0111\xe1nh gi\xe1",a0,a3,B.aLV,a0,c3))
c3=A.a(["\u0111\u0103ng k\xfd t\u1ea1m tr\xfa|khai b\xe1o t\u1ea1m tr\xfa|t\u1ea1m tr\xfa|khai b\xe1o l\u01b0u tr\xfa|tr\xecnh b\xe1o|\u0111\u0103ng k\xfd l\u01b0u tr\xfa|khai b\xe1o"],c2)
j.push(C.bi(a0,new C.bbQ(),A.a(["register with the police|temporary residence|police registration|register my stay"],c2),B.a99,"",B.abW,"",a0,b6,B.aOk,a0,c3))
c3=A.a(["gi\u1ea5y ph\xe9p|xin ph\xe9p|th\u1ee7 t\u1ee5c","ra \u0111\u1ea3o|ra l\xfd s\u01a1n|\u0111i l\xfd s\u01a1n|l\xean \u0111\u1ea3o|v\xe0o \u0111\u1ea3o"],c2)
j.push(C.bi(a0,new C.bc0(),A.a(["permit|permission","visit|island|ly son|do i need|need a|need any"],c2),B.aO,"foreign|foreigner|drone|driving",B.aU,"n\u01b0\u1edbc ngo\xe0i|kh\xe1ch t\xe2y|flycam|l\xe1i xe|vi\u1ec7t ki\u1ec1u",a0,b8,B.aIC,a0,c3))
c3=A.a(["ph\xed tham quan|v\xe9 tham quan|ph\xed v\xe0o \u0111\u1ea3o|ph\xed ra \u0111\u1ea3o|ph\xed m\xf4i tr\u01b0\u1eddng|thu ph\xed tham quan|m\u1ea5t ph\xed tham quan|v\xe9 v\xe0o c\u1ed5ng|ph\xed v\xe0o c\u1eeda|tham quan c\xf3 m\u1ea5t ti\u1ec1n"],c2)
j.push(C.bi(a0,a0,A.a(["entrance fee|entrance fees|entry fee|entry fees|admission|tourist fee|island fee"],c2),B.aO,"chua|museum|gate|app",B.aU,"ch\xf9a|hang|c\u1ed5ng t\xf2 v\xf2|nh\xe0 tr\u01b0ng b\xe0y|b\u1ea3o t\xe0ng|app",B.aNP,a1,B.aH1,a0,c3))
c3=A.a(["\xe1o kho\xe1c|\xe1o \u1ea5m|\xe1o l\u1ea1nh|c\xf3 l\u1ea1nh kh\xf4ng|l\u1ea1nh kh\xf4ng|\xe1o gi\xf3"],c2)
j.push(C.bi(a0,a0,A.a(["jacket|warm clothes|sweater|coat"],c2),B.aaH,"",B.abK,"m\xe1y l\u1ea1nh|ph\xf2ng|homestay|kh\xe1ch s\u1ea1n|nh\xe0 ngh\u1ec9|n\u01b0\u1edbc l\u1ea1nh|h\xf4m nay|ng\xe0y mai",a0,a6,B.aFN,a0,c3))
c3=A.a(["ong \u0111\u1ed1t|ong ch\xedch|b\u1ecb ong|c\xf4n tr\xf9ng c\u1eafn|c\xf4n tr\xf9ng \u0111\u1ed1t|s\u1ee9a|b\u1ecb s\u1ee9a|nhum \u0111\xe2m|c\u1ea7u gai|\u0111\u1ea1p c\u1ea7u gai"],c2)
j.push(C.bi(a0,new C.bc1(),A.a(["bee sting|wasp sting|insect bite|jellyfish|stung|sea urchin spine"],c2),B.ob,"eat|salad|porridge",B.oc,"m\xf3n|\u0103n nhum|ch\xe1o|g\u1ecfi",a0,b9,B.aH9,a0,c3))
c3=A.a(["t\xfai ni l\xf4ng|t\xfai nilon|nilon|nh\u1ef1a|\u0111\u1ed3 nh\u1ef1a"],c2)
j.push(C.bi(a0,a0,A.a(["plastic|plastic bag|plastic bags"],c2),B.aO,"",B.aU,"",B.pd,b2,B.aK1,a0,c3))
c3=A.a(["chu lai|\u0111\xe0 n\u1eb5ng|h\u1ed9i an|s\xe0i g\xf2n|h\u1ed3 ch\xed minh|hcm|tphcm|tp hcm|h\xe0 n\u1ed9i|s\xe2n bay|t\xe0u h\u1ecfa|xe l\u1eeda|ga qu\u1ea3ng ng\xe3i|xe kh\xe1ch|xe bu\xfdt|xe bus|qu\u1ea3ng ng\xe3i|hu\u1ebf|nha trang|\u0111\xe0 l\u1ea1t|quy nh\u01a1n","taxi|xe kh\xe1ch|xe bu\xfdt|xe bus|t\xe0u h\u1ecfa|xe l\u1eeda|bay|\u0111i sao|\u0111i th\u1ebf n\xe0o|\u0111i ti\u1ebfp|r\u1ed3i sao|t\u1edbi|\u0111\u1ebfn|ra|v\u1ec1|bao nhi\xeau|bao xa|t\u1eeb|c\xe1ch|xe"],c2)
j.push(C.jw(B.t1,A.a(["chu lai|da nang|danang|hoi an|hanoi|saigon|ho chi minh|hue|nha trang|quang ngai|airport","taxi|bus|train|fly|flight|how|from|to the port|far|get"],c2),"garlic|ferry times|province|park|special zone|catch my flight|make my flight|plane to ly son","t\u1ecfi|n\u01b0\u1edbc m\u1eafm|gi\u1edd t\xe0u|l\u1ecbch t\xe0u|m\u1ea5y gi\u1edd t\xe0u|\u1edf qu\u1ea3ng ng\xe3i|thu\u1ed9c|t\u1ec9nh n\xe0o|g\u1eedi xe|k\u1ecbp|c\xf4ng vi\xean|qu\xea|m\xf3n|h\xe0nh l\xfd",c3))
c3=A.a(["chuy\u1ebfn bay|s\xe2n bay|bay|m\xe1y bay","k\u1ecbp|tr\u1ec5|l\u1ee1|s\xe1t gi\u1edd|c\xe1ch m\u1ea5y ti\u1ebfng|tr\u01b0\u1edbc m\u1ea5y ti\u1ebfng"],c2)
j.push(C.bi(a0,new C.bc2(),A.a(["flight|plane|airport","catch|make my|miss|in time|same day|connect"],c2),B.Cs,"",B.BE,"",B.aJw,b8,B.aGz,a9,c3))
c3=A.a(["t\xe0u|tr\xean t\xe0u","wifi|wi fi|v\u1ec7 sinh|toilet|nh\xe0 v\u1ec7 sinh|wc|\u0111\u1ed3 \u0103n|\u0103n u\u1ed1ng|n\u01b0\u1edbc u\u1ed1ng|c\u0103ng tin|m\xe1y l\u1ea1nh|\u0111i\u1ec1u h\xf2a|\u1ed5 c\u1eafm|gi\u01b0\u1eddng n\u1eb1m|gh\u1ebf n\u1eb1m"],c2)
j.push(C.hK(B.aMx,B.aDt,new C.bc3(),A.a(["ferry|boat|ferries","wifi|toilet|toilets|restroom|bathroom|snacks|food on|air conditioning|power outlet"],c2),"restaurant|dao be","qu\xe1n|\u1edf \u0111\xe2u ngon|say",b8,c3))
c3=A.a(["c\u1ea5m t\xe0u|ng\u01b0ng t\xe0u|ng\u1eebng t\xe0u|t\xe0u ngh\u1ec9|t\xe0u d\u1eebng|kh\xf4ng xu\u1ea5t b\u1ebfn|t\xe0u kh\xf4ng ch\u1ea1y|c\u1ea5m bi\u1ec3n","s\xf3ng|gi\xf3|c\u1ea5p m\u1ea5y|c\u1ea5p bao nhi\xeau|m\u1ea5y m\xe9t|khi n\xe0o|v\xec sao|t\u1ea1i sao|ai quy\u1ebft|l\xfac n\xe0o"],c2)
j.push(C.bi(a0,new C.bc4(),A.a(["ferry stop|ferries stop|ferry cancelled|ferries cancelled|cancel the ferry","wave|waves|wind|when|why|who decides"],c2),B.ag3,"today|tomorrow",B.adZ,"h\xf4m nay|ng\xe0y mai|mai",B.aNj,b8,B.aD8,a0,c3))
c3=A.a(["c\xe1 t\u01b0\u01a1i|h\u1ea3i s\u1ea3n t\u01b0\u01a1i|c\xe1 s\u1ed1ng|\u0111\u1ed3 \u0111\xf4ng l\u1ea1nh|th\xf9ng x\u1ed1p|h\u1ea3i s\u1ea3n v\u1ec1|mang h\u1ea3i s\u1ea3n|mang c\xe1|\u0111em c\xe1|\u0111em h\u1ea3i s\u1ea3n|g\u1eedi h\u1ea3i s\u1ea3n"],c2)
j.push(C.bi(a0,new C.bc5(),A.a(["fresh fish|fresh seafood|frozen seafood|carry seafood|bring seafood"],c2),B.agr,"restaurant|eat|plane",B.aeR,"qu\xe1n|\u0103n \u1edf|nh\xe0 h\xe0ng|m\xe1y bay",a0,b8,B.aB2,a0,c3))
c3=A.a(["c\u1ea7n b\u1eb1ng l\xe1i|c\xf3 c\u1ea7n b\u1eb1ng l\xe1i|c\u1ea7n b\u1eb1ng l\xe1i kh\xf4ng|thu\xea xe m\xe1y c\xf3 c\u1ea7n b\u1eb1ng","xe|thu\xea|l\xe1i|ch\u1ea1y"],c2)
j.push(C.bi(a0,a0,A.a(["rent without a licence"],c2),B.aO,"",B.uf,"",a0,b7,B.aLR,a0,c3))
c3=A.a(["\u0111\xf3n \u1edf c\u1ea3ng|\u0111\xf3n t\u1ea1i c\u1ea3ng|\u0111\xf3n kh\xe1ch|\u0111\u01b0a \u0111\xf3n|ra c\u1ea3ng \u0111\xf3n|\u0111\xf3n m\xecnh|\u0111\xf3n t\u1eadn c\u1ea3ng|\u0111\xf3n em|xe \u0111\xf3n|\u0111\xf3n c\u1ea3ng|\u0111\xf3n ra c\u1ea3ng"],c2)
j.push(C.co(a0,A.a(["pick me up|pick us up|pickup|pick up|transfer from the port|port transfer"],c2),B.aO,"airport|da nang|chu lai",B.aU,"xe bu\xfdt|\u0111\xe0 n\u1eb5ng|chu lai|s\xe2n bay",a0,new C.bc6(),a0,a0,c3))
c3=A.a(["ch\u1eb7t ch\xe9m|b\u1ecb ch\xe9m|h\xe9t gi\xe1|n\xf3i th\xe1ch|m\u1eb7c c\u1ea3|tr\u1ea3 gi\xe1|b\u1ecb l\u1eeba|l\u1eeba \u0111\u1ea3o|\u0111\u1eaft kh\xf4ng|c\xf3 \u0111\u1eaft|m\u1eafc kh\xf4ng|gi\xe1 tr\xean tr\u1eddi"],c2)
j.push(C.bi(a0,new C.bc7(),A.a(["rip off|ripped off|overcharge|overcharged|scam|scams|bargain|haggle|expensive"],c2),B.oe,"ticket|room|hotel",B.u0,"v\xe9|ph\xf2ng",a0,a7,B.aEa,a0,c3))
c3=A.a(["tr\u01b0\u1eddng h\u1ecdc|\u0111i h\u1ecdc|h\u1ecdc sinh|tr\u01b0\u1eddng c\u1ea5p 3|tr\u01b0\u1eddng ti\u1ec3u h\u1ecdc|tr\u01b0\u1eddng m\u1ea7m non|nh\xe0 tr\u1ebb|tr\u01b0\u1eddng n\xe0o|c\xf3 tr\u01b0\u1eddng"],c2)
j.push(C.bi(a0,a0,A.a(["school|schools|kindergarten|students"],c2),B.aO,"ticket|discount|ferry",B.aU,"v\xe9|gi\u1ea3m gi\xe1|t\xe0u",B.f0,a2,B.aFB,a0,c3))
c3=A.a(["c\xf3 t\u1eeb bao gi\u1edd|c\xf3 t\u1eeb khi n\xe0o|bao nhi\xeau tu\u1ed5i|h\xecnh th\xe0nh khi n\xe0o|ng\u01b0\u1eddi x\u01b0a|ng\u01b0\u1eddi c\u1ed5|sa hu\u1ef3nh|ng\u01b0\u1eddi ch\u0103m|ai s\u1ed1ng \u0111\u1ea7u ti\xean|c\xf3 ng\u01b0\u1eddi \u1edf t\u1eeb","\u0111\u1ea3o|l\xfd s\u01a1n|c\xf3|s\u1ed1ng|\u1edf|ng\u01b0\u1eddi"],c2)
j.push(C.bi(a0,a0,A.a(["how old is|ancient people|sa huynh culture|cham people|first lived|oldest"],c2),B.ajq,"geopark|temple|pagoda|house",B.ad6,"c\xf4ng vi\xean \u0111\u1ecba ch\u1ea5t|nh\xe0 c\u1ed5|ch\xf9a|\u0111\xecnh|tr\u1ebb|b\xe9|em",B.f0,d,B.aDk,a0,c3))
c3=A.a(["gi\u1ecdng g\xec|gi\u1ecdng n\xf3i|n\xf3i gi\u1ecdng|ti\u1ebfng \u0111\u1ecba ph\u01b0\u01a1ng|n\xf3i ti\u1ebfng g\xec|ng\xf4n ng\u1eef|ng\u01b0\u1eddi d\xe2n n\xf3i|c\xf3 n\xf3i ti\u1ebfng anh|bi\u1ebft ti\u1ebfng anh"],c2)
j.push(C.bi(a0,a0,A.a(["what language|language do|english spoken|speak english|languages"],c2),B.ae1,"audio|change|switch|app|you speak",B.aeF,"gi\u1ecdng \u0111\u1ecdc|thuy\u1ebft minh|\u0111\u1ed5i|chuy\u1ec3n|b\u1ea1n n\xf3i|app",a0,"/settings",B.aEW,a0,c3))
c3=A.a(["h\xf2n n\xe0o|nh\u1eefng h\xf2n|c\xe1c h\xf2n|t\xean c\xe1c \u0111\u1ea3o|m\u1ea5y h\xf2n"],c2)
j.push(C.bi(a0,a0,A.a(["islets|which islands"],c2),B.anO,"",B.abr,"",a0,a2,B.aEG,a0,c3))
c3=A.a(["r\u1edbt v\xed|r\u01a1i v\xed|m\u1ea5t v\xed|r\u1edbt \u0111i\u1ec7n tho\u1ea1i|r\u01a1i \u0111i\u1ec7n tho\u1ea1i|m\u1ea5t gi\u1ea5y t\u1edd|m\u1ea5t c\u0103n c\u01b0\u1edbc|m\u1ea5t h\u1ed9 chi\u1ebfu|r\u1edbt \u0111\u1ed3|l\xe0m r\u01a1i"],c2)
j.push(C.bi(a0,new C.bbR(),A.a(["lost my passport|lost passport|dropped my"],c2),B.ank,"",B.apM,"",a0,"/map?point=util_police",B.aIg,a0,c3))
c3=A.a(["ch\xf3","d\u1eef|c\u1eafn|\u0111u\u1ed5i|th\u1ea3 r\xf4ng|s\u1ee3|nhi\u1ec1u|tr\xean \u0111\u1ea3o"],c2)
j.push(C.bi(a0,new C.bbS(),A.a(["dogs|stray dogs|dog bite","island|bite|bit|dangerous|safe|are there"],c2),B.ob,"bring|ferry|my dog|allow",B.oc,"mang|\u0111em|t\xe0u|nh\u1eadn",a0,b9,B.aEB,a0,c3))
c3=A.a(["ti\u1ec1n \u0111\xf4|\u0111\xf4 la|usd|\u0111\u1ed5i \u0111\xf4|\u0111\u1ed5i ngo\u1ea1i t\u1ec7|ngo\u1ea1i t\u1ec7|ti\u1ec1n n\u01b0\u1edbc ngo\xe0i"],c2)
j.push(C.bi(a0,a0,A.a(["dollars|usd|foreign currency|exchange money|currency exchange|change money|currency"],c2),B.acV,"",B.aaL,"",a0,b6,B.aLt,a0,c3))
c3=A.a(["s\u1ea1c \u0111i\u1ec7n tho\u1ea1i|s\u1ea1c pin|h\u1ebft pin|s\u1ea1c nh\u1edd|pin d\u1ef1 ph\xf2ng|s\u1ea1c d\u1ef1 ph\xf2ng"],c2)
j.push(C.bi(a0,a0,A.a(["charge my phone|charge phone|phone charging|power bank|battery died|out of battery"],c2),B.an3,"",B.agh,"",a0,b6,B.aJ3,a0,c3))
c3=A.a(["mu\u1ed7i|ki\u1ebfn|c\xf4n tr\xf9ng|r\u1eafn|thu\u1ed1c mu\u1ed7i|ch\u1ed1ng mu\u1ed7i"],c2)
j.push(C.bi(a0,a0,A.a(["mosquito|mosquitoes|insects|snakes|bugs"],c2),B.adi,"bite|bitten|sting",B.alJ,"\u0111\u1ed1t|c\u1eafn",a0,b6,B.aB8,a0,c3))
c3=A.a(["nh\u1eb7t san h\xf4|l\u1ea5y san h\xf4|san h\xf4 v\u1ec1|nh\u1eb7t \u0111\xe1|l\u1ea5y \u0111\xe1|l\u1ea5y c\xe1t|b\u1ebb san h\xf4|nh\u1eb7t v\u1ecf \u1ed1c|\u0111\xe1 v\u1ec1 nh\xe0|mang \u0111\xe1"],c2)
j.push(C.bi(a0,a0,A.a(["take coral|collect coral|pick up coral|take rocks|collect shells|take shells|take sand"],c2),B.ar0,"",B.aod,"",a0,a4,B.aJG,a0,c3))
for(c3=[B.aQT,B.aQG,B.aQA,B.aQZ,B.aQW],i=0;i<5;++i){w=c3[i].a
h=w[0]
g=w[1]
f=w[2]
e=w[3]
w=A.a([g],c2)
j.push(C.hK(h,B.Md,a0,A.a([f],c2),"moss","nh\xe0 th\u1edd t\u1ed5|nh\xe0 th\u1edd h\u1ecd|r\xeau",e,w))}c3=A.a(["\u0111\u1ea1o g\xec|t\xf4n gi\xe1o|theo \u0111\u1ea1o|ph\u1eadt gi\xe1o|c\xf4ng gi\xe1o|thi\xean ch\xfaa|cao \u0111\xe0i|tin l\xe0nh|nh\xe0 th\u1edd c\xf4ng gi\xe1o|nh\xe0 th\u1edd thi\xean ch\xfaa|nh\xe0 th\u1edd|th\xe1nh th\u1ea5t"],c2)
j.push(C.bi(a0,a0,A.a(["religion|religions|church|catholic|buddhist|believe in"],c2),B.aeh,"",B.amH,"nh\xe0 th\u1edd h\u1ecd|nh\xe0 th\u1edd t\u1ed5|nh\xe0 th\u1edd t\u1ed9c|ph\u1ea1m quang|v\xf5 v\u0103n",B.f0,a1,B.aBx,a0,c3))
c3=A.a(["m\u1ea5y ti\u1ebfng|bao l\xe2u|m\u1ea5t bao l\xe2u|bao nhi\xeau ph\xfat|m\u1ea5y ph\xfat","t\u1edbi \u0111\u1ea3o|ra \u0111\u1ea3o|ra t\u1edbi|\u0111\u1ebfn \u0111\u1ea3o|t\u1edbi l\xfd s\u01a1n|ra l\xfd s\u01a1n|t\u1edbi n\u01a1i"],c2)
j.push(C.jw(B.zY,A.a(["how long to the island"],c2),"dao be","\u0111\u1ea3o b\xe9|v\xf2ng|tr\u01b0\u1edbc",c3))
c3=A.a(["t\xe0u|chuy\u1ebfn|v\xe9","h\u1ee7y chuy\u1ebfn|b\u1ecb h\u1ee7y|t\xe0u h\u1ee7y|h\u1ee7y th\xec|t\xe0u ngh\u1ec9|kh\xf4ng ch\u1ea1y|c\u1ea5m bi\u1ec3n","ho\xe0n ti\u1ec1n|tr\u1ea3 ti\u1ec1n|l\u1ea5y l\u1ea1i ti\u1ec1n|\u0111\u1ec1n|l\xe0m sao|th\xec sao|ho\xe0n|ho\xe0n v\xe9"],c2)
j.push(C.bi(a0,new C.bbT(),A.a(["ferry|boat|ferries|sailing","cancelled|canceled|cancels","what if|refund|money back|what happens|what should"],c2),B.apE,"",B.aqu,"",B.Me,b8,B.aMH,a0,c3))
c3=A.a(["\u0111\u1eb7t ph\xf2ng tr\u01b0\u1edbc|\u0111\u1eb7t tr\u01b0\u1edbc ph\xf2ng|c\u1ea7n \u0111\u1eb7t ph\xf2ng|ph\u1ea3i \u0111\u1eb7t ph\xf2ng|\u0111\u1eb7t ph\xf2ng tr\u01b0\u1edbc bao l\xe2u|book ph\xf2ng|book tr\u01b0\u1edbc"],c2)
j.push(C.bi(a0,a0,A.a(["book a room in advance|book in advance|need to book|book ahead|reserve a room"],c2),B.Bu,"ticket|ferry",B.BU,"v\xe9|t\xe0u",a0,a3,B.aAV,a0,c3))
c3=A.a(["b\u1ea3o qu\u1ea3n|\u0111\u1ec3 \u0111\u01b0\u1ee3c bao l\xe2u|gi\u1eef \u0111\u01b0\u1ee3c bao l\xe2u|c\u1ea5t sao|c\u1ea5t th\u1ebf n\xe0o|\u0111\u1ec3 l\xe2u|b\u1ecb m\u1ecdc m\u1ea7m|m\u1ecdc m\u1ea7m"],c2)
j.push(C.bi(B.Mf,a0,A.a(["store garlic|keep garlic|how long does garlic|storage"],c2),B.ue,"",B.u2,"h\u1ea3i s\u1ea3n|c\xe1|m\u1ef1c|xe|h\xe0nh l\xfd",a0,a4,B.aB0,a0,c3))
c3=A.a(["g\u1eedi t\u1ecfi|g\u1eedi h\xe0ng|g\u1eedi qu\xe0|ship t\u1ecfi|ship v\u1ec1|g\u1eedi v\u1ec1|g\u1eedi b\u01b0u \u0111i\u1ec7n|ship h\xe0ng|chuy\u1ec3n ph\xe1t|g\u1eedi \u0111\u1ed3 v\u1ec1"],c2)
j.push(C.bi(a0,a0,A.a(["ship garlic|send garlic|mail|send home|ship home|shipping|courier"],c2),B.tX,"ferry",B.ui,"h\xe0nh l\xfd|ph\xf2ng",a0,"/map?point=util_post",B.aBZ,a0,c3))
c3=A.a(["ch\u1ee9ng ch\u1ec9 l\u1eb7n|b\u1eb1ng l\u1eb7n|c\u1ea7n ch\u1ee9ng ch\u1ec9|c\xf3 c\u1ea7n b\u1eb1ng|ch\u1ee9ng ch\u1ec9","l\u1eb7n|l\u1eb7n b\xecnh"],c2)
j.push(C.bi(a0,a0,A.a(["diving licence|diving license|certificate|certified|padi"],c2),B.abc,"",B.apD,"",a0,b4,B.aC1,a0,c3))
c3=A.a(["ph\u1ecfng n\u1eafng|ch\xe1y n\u1eafng|b\u1ecfng n\u1eafng|r\xe1t da|da b\u1ecb \u0111\u1ecf"],c2)
j.push(C.bi(a0,new C.bbU(),A.a(["sunburn|sunburned|sunburnt"],c2),B.Bi,"",B.Ch,"",a0,b9,B.aKs,a0,c3))
c3=A.a(["tr\u1eddi n\xf3ng|n\xf3ng qu\xe1|n\u1eafng qu\xe1|n\u1eafng n\xf3ng|\u0111i \u0111\xe2u m\xe1t|ch\u1ed7 n\xe0o m\xe1t|tr\xe1nh n\u1eafng"],c2)
j.push(C.bi(a0,a0,A.a(["too hot|so hot|hot day|cool place|escape the heat"],c2),B.adM,"",B.aep,"",a0,c0,B.aFL,a0,c3))
c3=A.a(["an to\xe0n kh\xf4ng|c\xf3 an to\xe0n|an ninh|tr\u1ed9m c\u1eafp|c\xf3 tr\u1ed9m|m\u1ea5t tr\u1ed9m kh\xf4ng|nguy hi\u1ec3m kh\xf4ng|t\u1ec7 n\u1ea1n"],c2)
j.push(C.bi(a0,new C.bbV(),A.a(["is it safe|is the island safe|safe island|crime|theft|dangerous","island|ly son|it|there|road|at night|crime|theft"],c2),B.an0,"swim|alone|solo|ferry|water|food|drink|dogs|dog",B.aly,"t\u1eafm|b\u01a1i|l\u1eb7n|m\u1ed9t m\xecnh|1 m\xecnh|t\xe0u|n\u01b0\u1edbc|hang|n\xfai|gi\u1ebfng|\u0111i \u0111\xeam|ch\xf3",a0,b6,B.aI1,a0,c3))
c3=A.a(["n\u01b0\u1edbc bi\u1ec3n|bi\u1ec3n","s\u1ea1ch kh\xf4ng|c\xf3 s\u1ea1ch|\xf4 nhi\u1ec5m|trong kh\xf4ng|c\xf3 trong|nhi\u1ec1u r\xe1c"],c2)
j.push(C.bi(a0,a0,A.a(["sea|beach|water","clean|dirty|polluted|clear"],c2),B.BF,"drink|tap|well",B.BA,"u\u1ed1ng|gi\u1ebfng",a0,b2,B.aAf,a0,c3))
c3=A.a(["ai cai qu\u1ea3n|ai qu\u1ea3n l\xfd \u0111\u1ea3o|ch\u1ee7 t\u1ecbch \u0111\u1ea3o|ch\u1ee7 t\u1ecbch \u0111\u1eb7c khu|b\xed th\u01b0|\u1ee7y ban nh\xe2n d\xe2n|ubnd|ch\xednh quy\u1ec1n"],c2)
j.push(C.bi(a0,a0,A.a(["who runs the island|government office|mayor|authorities|people s committee"],c2),B.aO,"",B.aU,"",a0,a0,B.aFH,"https://lyson.quangngai.gov.vn/",c3))
c3=A.a(["c\u1eb7p \u0111\xf4i|hai v\u1ee3 ch\u1ed3ng|ng\u01b0\u1eddi y\xeau|v\u1ee3 ch\u1ed3ng|l\xe3ng m\u1ea1n|tu\u1ea7n tr\u0103ng m\u1eadt|tr\u0103ng m\u1eadt|h\u1eb9n h\xf2|b\u1ea1n g\xe1i|b\u1ea1n trai"],c2)
j.push(C.bi(a0,a0,A.a(["couple|couples|romantic|honeymoon|girlfriend|boyfriend"],c2),B.ak6,"room|hotel|homestay|cost",B.ajp,"ph\xf2ng|ng\u1ee7|homestay|kh\xe1ch s\u1ea1n|bao nhi\xeau|chi ph\xed",a0,"/itinerary",B.aK5,a0,c3))
c3=A.a(["x\xf3a t\xe0i kho\u1ea3n|xo\xe1 t\xe0i kho\u1ea3n|h\u1ee7y t\xe0i kho\u1ea3n|x\xf3a d\u1eef li\u1ec7u|xo\xe1 d\u1eef li\u1ec7u|x\xf3a th\xf4ng tin"],c2)
j.push(C.bi(a0,a0,A.a(["delete my account|delete account|remove my account|delete my data"],c2),B.Cr,"",B.Bk,"",a0,c1,B.aL0,a0,c3))
c3=A.a(["theo d\xf5i v\u1ecb tr\xed|l\u1ea5y v\u1ecb tr\xed|l\u01b0u v\u1ecb tr\xed|theo d\xf5i t\xf4i|theo d\xf5i m\xecnh|thu th\u1eadp th\xf4ng tin|thu th\u1eadp d\u1eef li\u1ec7u|b\u1ea3o m\u1eadt|ri\xeang t\u01b0|l\u1ed9 th\xf4ng tin|b\xe1n th\xf4ng tin"],c2)
j.push(C.bi(a0,a0,A.a(["track me|tracking|my location|privacy|collect data|my data|personal data"],c2),B.abG,"delete|remove",B.ap4,"x\xf3a|xo\xe1",a0,"/privacy",B.aGg,a0,c3))
c3=A.a(["kh\xf4ng n\xean l\xe0m g\xec|\u0111\u1eebng l\xe0m g\xec|c\u1ea5m g\xec|\u0111i\u1ec1u c\u1ea5m|ki\xeang g\xec|ki\xeang k\u1ef5|l\u01b0u \xfd g\xec|c\u1ea7n l\u01b0u \xfd"],c2)
j.push(C.bi(a0,a0,A.a(["should i not do|not do on|what to avoid|rules on the island|taboo|etiquette"],c2),B.adG,"ferry",B.anj,"t\xe0u|v\xe9|m\xe1y bay",a0,b6,B.aLU,a0,c3))
c3=A.a(["s\u1ed1t r\xe9t|s\u1ed1t xu\u1ea5t huy\u1ebft|d\u1ecbch b\u1ec7nh|ti\xeam ph\xf2ng|ti\xeam v\u1eafc xin|v\u1eafc xin"],c2)
j.push(C.bi(a0,new C.bbW(),A.a(["malaria|dengue|vaccine|vaccination|vaccinations"],c2),B.Bi,"",B.Ch,"",a0,b6,B.aBq,a0,c3))
c3=A.a(["v\xec sao t\xean l\xe0 l\xfd s\u01a1n|sao g\u1ecdi l\xe0 l\xfd s\u01a1n|t\xean l\xfd s\u01a1n|l\xfd s\u01a1n ngh\u0129a l\xe0|ngh\u0129a c\u1ee7a t\xean"],c2)
j.push(C.bi(a0,a0,A.a(["called ly son|name ly son|ly son mean|meaning of ly son|name of the island"],c2),B.ar8,"",B.aiY,"",a0,d,B.aJy,a0,c3))
c3=A.a(["h\xf3c x\u01b0\u01a1ng|m\u1eafc x\u01b0\u01a1ng|h\xf3c|b\u1ecb ngh\u1eb9n|ngh\u1eb9n"],c2)
j.push(C.bi(a0,new C.bbX(),A.a(["fish bone|fishbone|choking|choke|stuck in my throat"],c2),B.ob,"",B.oc,"",a0,b9,B.aHX,a0,c3))
c3=A.a(["ti\u1ec3u \u0111\u01b0\u1eddng|b\u1ec7nh n\u1ec1n|hen suy\u1ec5n|suy\u1ec5n|\u0111\u1ed9ng kinh|ch\u1ea1y th\u1eadn|ng\u01b0\u1eddi b\u1ec7nh|b\u1ec7nh m\xe3n t\xednh|d\u1ecb \u1ee9ng"],c2)
j.push(C.bi(a0,new C.bbY(),A.a(["diabetes|diabetic|asthma|allergy|allergies|epilepsy|chronic"],c2),B.amt,"seafood",B.amE,"h\u1ea3i s\u1ea3n",a0,b9,B.aBr,a0,c3))
c3=A.a(["b\u1ea3o hi\u1ec3m du l\u1ecbch|mua b\u1ea3o hi\u1ec3m|b\u1ea3o hi\u1ec3m"],c2)
j.push(C.bi(a0,a0,A.a(["travel insurance|insurance"],c2),B.ag_,"",B.abs,"",a0,b6,B.aBL,a0,c3))
c3=A.a(["bia|r\u01b0\u1ee3u|nh\u1eadu","b\xe1n|c\xf3|gi\xe1|u\u1ed1ng|bao nhi\xeau|kh\xf4ng"],c2)
j.push(C.bi(a0,a0,A.a(["beer|alcohol|wine|cocktail","much|where|buy|sell|have|price|is there|can i"],c2),B.ab_,"garlic|ferry|plane|ride",B.agq,"r\u01b0\u1ee3u t\u1ecfi|l\xean t\xe0u|m\xe1y bay|l\xe1i",a0,a7,B.aLy,a0,c3))
c3=A.a(["\u0111\u1ea3o l\u1edbn hay \u0111\u1ea3o b\xe9|\u0111\u1ea3o b\xe9 hay \u0111\u1ea3o l\u1edbn|\u0111\u1ea3o n\xe0o \u0111\u1eb9p|\u0111\u1ea3o n\xe0o h\u01a1n|\u0111\u1ea3o n\xe0o vui|n\xean \u0111i \u0111\u1ea3o n\xe0o|so s\xe1nh \u0111\u1ea3o"],c2)
j.push(C.bi(a0,a0,A.a(["which island|main island or|better island"],c2),B.abR,"",B.aev,"",a0,a1,B.aMD,a0,c3))
c3=A.a(["\xedt ng\u01b0\u1eddi|v\u1eafng ng\u01b0\u1eddi|\xedt kh\xe1ch|y\xean t\u0129nh|kh\xf4ng \u0111\xf4ng|tr\xe1nh \u0111\xf4ng","ch\u1ed7|n\u01a1i|\u0111i\u1ec3m|\u0111\xe2u|b\xe3i"],c2)
j.push(C.bi(a0,a0,A.a(["least crowded|less crowded|quiet place|quiet spot|avoid crowds|hidden gem|hidden gems"],c2),B.afS,"stay|hotel|homestay|room",B.akz,"ng\u1ee7|ph\xf2ng|homestay|kh\xe1ch s\u1ea1n|\u1edf l\u1ea1i",a0,a1,B.aOl,a0,c3))
c3=A.a(["h\xf4m nay c\xf3 g\xec|c\xf3 g\xec vui|c\xf3 g\xec ch\u01a1i|h\xf4m nay ch\u01a1i g\xec|h\xf4m nay \u0111i \u0111\xe2u|ch\xe1n qu\xe1|gi\u1edd \u0111i \u0111\xe2u"],c2)
j.push(C.bi(a0,a0,A.a(["what is on today|what to do today|i am bored|bored"],c2),B.adj,"evening|rain|ferry|dao be",B.ace,"\u0111\u1ea3o b\xe9|t\u1ed1i|m\u01b0a|t\xe0u|l\u1ec5|s\u1ef1 ki\u1ec7n|\u0103n",a0,a1,B.aIW,a0,c3))
c3=A.a(["m\u1ea5t v\xe9|r\u1edbt v\xe9|l\xe0m m\u1ea5t v\xe9|qu\xean v\xe9|v\xe9 b\u1ecb \u01b0\u1edbt"],c2)
j.push(C.bi(a0,new C.bbZ(),A.a(["lost my ticket|lost ticket|lost the ticket"],c2),B.anX,"",B.ar3,"",B.Me,b8,B.aPk,a0,c3))
c3=A.a(["t\xe0u","ch\u1edf \u0111\u01b0\u1ee3c bao nhi\xeau|bao nhi\xeau ng\u01b0\u1eddi|bao nhi\xeau ch\u1ed7|bao nhi\xeau gh\u1ebf|m\u1ea5y ch\u1ed7|s\u1ee9c ch\u1ee9a"],c2)
j.push(C.hK(B.aOt,B.aKr,new C.bc_(),A.a(["how many people|how many seats|capacity","ferry|boat"],c2),"","gi\xe1|ti\u1ec1n",b8,c3))
c3=A.a(["c\u1ea5m xe|\u0111\u01b0\u1eddng c\u1ea5m|c\u1ea5m \u0111\u01b0\u1eddng|\u0111\u01b0\u1eddng b\u1ecb ch\u1eb7n|\u0111\u01b0\u1eddng n\xe0o c\u1ea5m"],c2)
j.push(C.hK(B.aIh,B.aIO,a0,A.a(["closed road|closed roads|road closed|no vehicles"],c2),"","",a2,c3))
c3=A.a(["c\xfap n\u01b0\u1edbc|m\u1ea5t n\u01b0\u1edbc|h\u1ebft n\u01b0\u1edbc|thi\u1ebfu n\u01b0\u1edbc|n\u01b0\u1edbc y\u1ebfu"],c2)
j.push(C.hK(B.aEh,B.aOL,a0,A.a(["water cut|water cuts|no water|run out of water"],c2),"","ng\u01b0\u1eddi|c\u01a1 th\u1ec3|say n\u1eafng",b6,c3))
c3=A.a(["dorm|gi\u01b0\u1eddng t\u1ea7ng|ph\xf2ng t\u1eadp th\u1ec3|ng\u1ee7 t\u1eadp th\u1ec3|ph\xf2ng chung"],c2)
j.push(C.hK(B.aN0,B.aGG,a0,A.a(["dorm|dorms|bunk bed|shared room|hostel bed"],c2),"","",a3,c3))
c3=A.a(["th\u1ef1c \u0111\u01a1n ti\u1ebfng anh|menu ti\u1ebfng anh"],c2)
j.push(C.hK(B.aFu,B.aM4,a0,A.a(["english menu|english menus|menu in english|menus in english"],c2),"","",a7,c3))
c3=A.a(["ch\u1ee5p h\xecnh v\u1edbi ru\u1ed9ng t\u1ecfi|ch\u1ee5p \u1ea3nh ru\u1ed9ng t\u1ecfi|v\xe0o ru\u1ed9ng t\u1ecfi|xu\u1ed1ng ru\u1ed9ng|ru\u1ed9ng t\u1ecfi ch\u1ee5p|ch\u1ee5p ru\u1ed9ng t\u1ecfi"],c2)
j.push(C.bi(B.aK6,a0,A.a(["photo in the garlic|walk in the garlic|photos of garlic fields"],c2),B.alz,"",B.amz,"",a0,a5,B.aKE,a0,c3))
c3=A.a(["kh\xf3a app|kho\xe1 app|m\u1eadt kh\u1ea9u app|\u0111\u1eb7t m\u1eadt kh\u1ea9u cho app|kh\xf3a b\u1eb1ng v\xe2n tay"],c2)
j.push(C.bi(a0,a0,A.a(["lock the app|app password|passcode"],c2),B.Cr,"",B.Bk,"",a0,c1,B.aFj,a0,c3))
c3=A.a(["ch\xf9a","\u0111\u1eb9p nh\u1ea5t|linh thi\xeang nh\u1ea5t|n\xean \u0111i|n\u1ed5i ti\u1ebfng nh\u1ea5t|n\xe0o \u0111\u1eb9p|n\xe0o n\u1ed5i ti\u1ebfng"],c2)
j.push(C.bi(a0,a0,A.a(["pagoda|temple","best|most beautiful|famous|which"],c2),B.Cw,"",B.Cw,"",a0,c0,B.aLd,a0,c3))
c3=A.a(["b\u1ea1n c\xf3 h\u1ecdc|c\xf3 h\u1ecdc th\xeam|h\u1ecdc m\u1ed7i ng\xe0y|h\u1ecdc h\u1eb1ng ng\xe0y|h\u1ecdc t\u1eeb \u0111\xe2u|\u0111\u01b0\u1ee3c d\u1ea1y|ai d\u1ea1y b\u1ea1n|ai d\u1ea1y em|bi\u1ebft t\u1eeb \u0111\xe2u|d\u1eef li\u1ec7u t\u1eeb \u0111\xe2u|ngu\u1ed3n t\u1eeb \u0111\xe2u|l\u1ea5y tin \u1edf \u0111\xe2u|th\xf4ng tin t\u1eeb \u0111\xe2u|c\u1eadp nh\u1eadt khi n\xe0o"],c2)
j.push(C.bi(a0,a0,A.a(["do you learn|learn new|learn every day|who taught you|where do you get|your sources|data come from|how often updated"],c2),B.adu,"",B.afP,"",B.aFF,"/credits",B.aBH,a0,c3))
return j},
ba7:function ba7(d){this.a=d},
ba6:function ba6(d){this.a=d},
b99:function b99(){},
b9a:function b9a(){},
b9b:function b9b(){},
b9m:function b9m(){},
b9t:function b9t(){},
b9u:function b9u(){},
b9v:function b9v(){},
b9w:function b9w(){},
b9x:function b9x(){},
b96:function b96(){},
b9y:function b9y(){},
b9z:function b9z(){},
b9c:function b9c(d){this.a=d},
b94:function b94(d){this.a=d},
b95:function b95(){},
b9d:function b9d(d){this.a=d},
b93:function b93(d){this.a=d},
b9e:function b9e(){},
b9f:function b9f(){},
b9g:function b9g(){},
b9h:function b9h(){},
b9i:function b9i(){},
bev:function bev(){},
bc8:function bc8(d,e,f,g,h,i,j,k){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j
_.w=k},
bbO:function bbO(){},
bbP:function bbP(d){this.a=d},
bbN:function bbN(d){this.a=d},
bbQ:function bbQ(){},
bc0:function bc0(){},
bc1:function bc1(){},
bc2:function bc2(){},
bc3:function bc3(){},
bc4:function bc4(){},
bc5:function bc5(){},
bc6:function bc6(){},
bc7:function bc7(){},
bbR:function bbR(){},
bbS:function bbS(){},
bbT:function bbT(){},
bbU:function bbU(){},
bbV:function bbV(){},
bbW:function bbW(){},
bbX:function bbX(){},
bbY:function bbY(){},
bbZ:function bbZ(){},
bc_:function bc_(){},
bwn(d){var w,v,u,t,s,r=A.a([],x.s)
for(w=d.b,v=w.length,u=0;u<w.length;w.length===v||(0,A.z)(w),++u){t=w[u]
s=!1
if(t.length>1)if(!$.bAU().n(0,t)){s=A.a7("^\\d+$",!0,!1,!1)
s=!s.b.test(t)}if(s)r.push(t)}return r},
bxF(a2,a3){var w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1=C.bwn(a2)
if(a1.length===0)return B.ok
w=new C.bf0(a2)
v=a2.b
u=w.$1(v)
t=A.a([],x.bJ)
for(s=a3.length,r=x.N,q=A.J(a1).c,p=x.s,o=0;o<a3.length;a3.length===s||(0,A.z)(a3),++o){n=a3[o]
m=w.$1(C.dU(n.a).b)
l=A.a([],p)
for(k=a1.length,j=0;j<a1.length;a1.length===k||(0,A.z)(a1),++j){i=a1[j]
h=w.$1(A.a([i],p))
if(A.Ha(m,h,0))l.push(i)}if(l.length===0)continue
for(g=0,f=0;e=f+1,e<v.length;f=e){d=v[f]
a0=v[e]
if(!D.c.n(l,d)||!D.c.n(l,a0))continue
k=w.$1(A.a([d,a0],p))
if(A.Ha(m,k,0)){k=w.$1(A.a([d,a0],p))
k=A.Ha(u,k,0)}else k=!1
if(k)++g}if(g===0)k=!(a1.length===1&&D.c.gbS(a1).length>7)
else k=!1
if(k)continue
k=A.lw(l,r).a
h=A.lw(a1,q).a
if(A.lw(l,r).a/A.lw(a1,q).a>=0.6)t.push(new A.abI(n,k/h+g*0.25))}D.c.c0(t,new C.bf_())
v=A.a([],x.a)
for(s=t.length,o=0;o<t.length;t.length===s||(0,A.z)(t),++o)v.push(t[o].a)
return v},
bar(d){var w,v,u,t,s,r,q=A.a([],x.s)
for(w=A.cU(d,0,x.F),v=J.ai(w.a),w=w.b,u=new A.cC(v,w);u.q();){t=u.c
t=t>=0?new A.c(w+t,v.gE()):A.a2(A.b5())
t=A.cJ(t.b.b,0,null).afa(""+(t.a+1))
s=t.w
if(s===$){r=t.aAx()
t.w!==$&&A.ag()
t.w=r
s=r}q.push(s)}return q},
bvG(d){var w,v,u,t,s,r,q=A.a([],x.s)
for(w=A.cU(d,0,x.F),v=J.ai(w.a),w=w.b,u=new A.cC(v,w);u.q();){t=u.c
t=t>=0?new A.c(w+t,v.gE()):A.a2(A.b5())
s=t.b
t=""+(t.a+1)
r="B\xe0i "+t
t="Article "+t
t=$.d().a===D.b?t:r
r=s.e
q.push("\u2022 "+t+", "+(""+A.ab(r)+"/"+A.a1(r)+"/"+A.ao(r))+": "+s.a+" ("+s.c+")")}return D.c.L(q,"\n")},
bSP(d,e,f){var w,v,u,t,s,r,q,p,o,n=null,m=A.a([],x.a)
for(w=J.ai(e),v=f.a,u=f.b;w.q();){t=w.gE()
s=t.e
r=s.a
if(r<=v)s=r===v&&s.b>u
else s=!0
if(!s)m.push(t)}if(m.length===0){m=$.d().a===D.b
w=m?"I could not load news about L\xfd S\u01a1n. Try again when you are online.":"M\xecnh ch\u01b0a t\u1ea3i \u0111\u01b0\u1ee3c tin v\u1ec1 L\xfd S\u01a1n. B\u1ea1n th\u1eed l\u1ea1i khi c\xf3 m\u1ea1ng."
return new C.bF(w,n,n,D.p,B.a1,m?B.tZ:B.tY,n,n,n)}w=C.bxF(d,m)
v=x.S
q=A.ca(w,0,A.cP(3,"count",v),A.J(w).c).cq(0)
w=C.bwn(d).length
p=q.length!==0?q:A.ca(m,0,A.cP(3,"count",v),x.F).cq(0)
if(q.length!==0){m=$.d()
o=m.a===D.b?"Articles about that:":"B\xe0i b\xe1o c\xf3 nh\u1eafc t\u1edbi \u0111i\u1ec1u b\u1ea1n h\u1ecfi:"}else if(w!==0){m=$.d()
w=m.a===D.b?"I have no article about exactly that yet. The latest about L\xfd S\u01a1n:":"M\xecnh ch\u01b0a c\xf3 b\xe0i n\xe0o \u0111\xfang \u0111i\u1ec1u b\u1ea1n h\u1ecfi. Tin m\u1edbi nh\u1ea5t v\u1ec1 L\xfd S\u01a1n:"
o=w}else{m=$.d()
w=m.a===D.b?"The latest about L\xfd S\u01a1n:":"Tin m\u1edbi nh\u1ea5t v\u1ec1 L\xfd S\u01a1n:"
o=w}w=C.bvG(p)
v=m.a===D.b?y.L:y.t
u=D.c.gN(C.bar(p))
t=C.bar(p)
t=A.ca(t,1,n,A.J(t).c).cq(0)
m=m.a===D.b
s=m?B.tZ:B.tY
m=m?"news":"tin t\u1ee9c"
return new C.bF(o+"\n\n"+w,v,u,t,B.a1,s,m,n,n)},
bSO(d,e,f){var w,v,u,t,s,r,q,p=null,o=A.a([],x.a)
for(w=J.ai(e),v=f.a,u=f.b;w.q();){t=w.gE()
s=t.e
r=s.a
if(r<=v)s=r===v&&s.b>u
else s=!0
if(!s)o.push(t)}o=C.bxF(d,o)
q=A.ca(o,0,A.cP(2,"count",x.S),A.J(o).c).cq(0)
if(q.length===0)return p
o=$.d()
w=o.a===D.b?"I do not have the answer in the app yet, but there is an article about it:":"M\xecnh ch\u01b0a c\xf3 c\xe2u tr\u1ea3 l\u1eddi trong app, nh\u01b0ng b\xe1o c\xf3 b\xe0i n\xf3i t\u1edbi chuy\u1ec7n n\xe0y:"
v=C.bvG(q)
u=o.a===D.b?y.L:y.t
t=D.c.gN(C.bar(q))
s=C.bar(q)
s=A.ca(s,1,p,A.J(s).c).cq(0)
o=o.a===D.b?B.tZ:B.tY
return new C.bF(w+"\n\n"+v,u,t,s,B.a1,o,p,p,p)},
bf0:function bf0(d){this.a=d},
bf_:function bf_(){},
H3(d,e){var w
if(e==null||d==="bike"||d==="tour")w=""
else w="&island="+(e?"small":"main")
return"/booking?seg="+d+w},
bmp(d,e){var w
if(D.c.b7($.by().gbI(),new C.beG(d,e))){if(e==null)w=""
else w="&island="+(e?"small":"main")
w="/map?list="+d+w}else w=null
return w},
bPc(d){var w=A.a([],x.s)
if(D.c.b7($.cq().gbI(),new C.bb1(d)))w.push("/map?point="+d)
return w},
ahp(d){var w
if(d.Y("\u0111\u1ea3o b\xe9|\u0111\u1ea3o nh\u1ecf|an b\xecnh",!0)!=null||d.W("dao be|small island|an binh",!0)!=null)w=!0
else w=d.Y("\u0111\u1ea3o l\u1edbn",!0)!=null||d.W("dao lon|main island|big island",!0)!=null?!1:null
return w},
bPe(d,e){var w,v,u,t,s,r=A.a([],x.X)
for(w=A.a7("(\\d{1,2}):(\\d{2})",!0,!1,!1).jG(0,d.y),w=new A.kW(w.a,w.b,w.c),v=x.e;w.q();){u=w.d
t=(u==null?v.a(u):u).b
s=t[1]
s.toString
s=A.cw(s,null)
t=t[2]
t.toString
r.push(s*60+A.cw(t,null))}return r.length===2&&r[0]<=e&&e<r[1]},
bvO(d,e){var w=C.byw(d.b+" | "+d.w+" | "+d.r+" | "+d.e)
return D.c.b7(A.a(e.split("|"),x.s),new C.baO(w))},
bvF(d,e){var w,v,u,t=A.aW(d.b),s=A.aW(d.d),r=d.x,q=r.length!==0
if(q&&!D.d.a7(r,"[")){if(q&&!D.d.a7(r,"["))r=A.kc(r)
else r=$.d().a===D.b?"Price unavailable":"Ch\u01b0a c\xf3 th\xf4ng tin gi\xe1"
r+=", "}else r=""
q=d.f
if(q.length!==0&&!D.d.a7(q,"[")){w=$.d()
q=(w.a===D.b?"phone":"\u0110T")+" "+q}else{q=$.d()
w=q.a===D.b?"no phone number yet":"ch\u01b0a c\xf3 s\u1ed1 \u0111i\u1ec7n tho\u1ea1i"
v=w
w=q
q=v}if(e){u=d.y
u=u.length!==0&&!D.d.a7(u,"[")}else u=!1
if(u){w=w.a===D.b?"open":"m\u1edf"
w=", "+w+" "+d.gmr()}else w=""
if(d.h9(new A.ak(Date.now(),0,!1))===D.ic){u=d.h9(new A.ak(Date.now(),0,!1))
u.toString
u=". "+A.GU(u,d.c)}else u=""
return"\u2022 "+t+" ("+s+")\n  "+r+q+w+u},
bUA(d,e){var w=B.uF.h(0,d)
if(w==null)w=B.ua
return D.c.b7(w,new C.bhS(e))},
bxz(d){var w,v,u,t,s,r,q,p,o,n,m=A.a([],x.s)
for(w=d.a,v=w[3],u=v.length,t=0;t<v.length;v.length===u||(0,A.z)(v),++t){s=v[t]
r=w[2]
q=s.a
p=q[1]
o=q[2]
n=$.d()
if(!D.c.n(r,n.a===D.b?o:p)){r=q[1]
q=q[2]
m.push(n.a===D.b?q:r)}}return D.c.L(m,", ")},
ahj(d,e,f,g){var w,v,u,t,s,r,q,p,o,n,m="homestay|homestays",l=e.Y("kh\xe1ch s\u1ea1n",!0)!=null||e.W("hotel|hotels",!0)!=null,k=e.Y(m,!0)!=null||e.W(m,!0)!=null,j=$.by().gbI(),i=A.J(j).i("C<1>"),h=A.W(new A.C(j,new C.bdu(d),i),!0,i.i("E.E"))
if(f!=null&&d!=="bike"){j=A.J(h).i("C<1>")
h=A.W(new A.C(h,new C.bdv(f),j),!0,j.i("E.E"))}if(d==="stay"){j=new C.bdC()
if(l&&!k&&D.c.b7(h,j)){i=A.J(h).i("C<1>")
h=A.W(new A.C(h,j,i),!0,i.i("E.E"))}if(k&&!l&&D.c.b7(h,new C.bdw())){i=A.J(h).i("C<1>")
h=A.W(new A.C(h,new C.bdx(j),i),!0,i.i("E.E"))}}j=!1
if(d==="tour")if(f===!0)j=!(e.Y("l\u1eb7n|c\xe2u c\xe1",!0)!=null||e.W("snorkel|snorkeling|dive|diving|fishing",!0)!=null)
if(j){j=A.J(h).i("C<1>")
w=A.W(new A.C(h,new C.bdy(),j),!0,j.i("E.E"))
if(w.length!==0)h=w}j=A.a([],x.d)
i=B.uF.h(0,d)
if(i==null)i=B.ua
v=i.length
u=0
for(;u<v;++u){t=i[u]
s=t.a
r=s[4]
s=s[0]
if(e.Y(r,!0)!=null||e.W(s,!0)!=null)j.push(t)}q=A.a([],x.s)
for(i=j.length,u=0;u<j.length;j.length===i||(0,A.z)(j),++u){t=j[u]
v=A.J(h).i("C<1>")
p=A.W(new A.C(h,new C.bdz(t),v),!0,v.i("E.E"))
if(p.length===0){v=t.a
s=v[1]
v=v[2]
q.push($.d().a===D.b?v:s)}else h=p}if(d==="eat")if(e.Y("khuya|\u0103n khuya|\u0111\xeam khuya",!0)!=null||e.W("late night|midnight",!0)!=null)o=1320
else{if(e.Y("s\xe1ng|\u0103n s\xe1ng|b\u1eefa s\xe1ng|bu\u1ed5i s\xe1ng",!0)!=null||e.W("breakfast|morning",!0)!=null)i=420
else if(e.Y("tr\u01b0a|\u0103n tr\u01b0a|bu\u1ed5i tr\u01b0a",!0)!=null||e.W("lunch|noon",!0)!=null)i=720
else i=e.Y("t\u1ed1i|\u0103n t\u1ed1i|bu\u1ed5i t\u1ed1i|t\u1ed1i nay",!0)!=null||e.W("dinner|tonight|evening",!0)!=null?1140:null
o=i}else o=null
if(o!=null){i=A.J(h).i("C<1>")
n=A.W(new A.C(h,new C.bdA(o),i),!0,i.i("E.E"))
if(n.length===0){if(o<600)i=$.d().a===D.b?"open early in the morning":"m\u1edf c\u1eeda bu\u1ed5i s\xe1ng s\u1edbm"
else i=$.d().a===D.b?"open at that time":"m\u1edf c\u1eeda l\xfac \u0111\xf3"
q.push(i)}else h=n}if(g!=null){i=A.J(h).i("C<1>")
h=A.W(new A.C(h,new C.bdB(g),i),!0,i.i("E.E"))}return new A.ac1([h,o,q,j])},
bT6(d){var w=d.x,v=w.length!==0
if(v&&!D.d.a7(w,"["))if(v&&!D.d.a7(w,"["))w=A.kc(w)
else w=$.d().a===D.b?"Price unavailable":"Ch\u01b0a c\xf3 th\xf4ng tin gi\xe1"
else w=$.d().a===D.b?"no price yet":"ch\u01b0a c\xf3 gi\xe1"
w=A.a([w],x.s)
v=d.f
if(v.length!==0&&!D.d.a7(v,"["))w.push(($.d().a===D.b?"phone":"\u0110T")+" "+v)
if(d.h9(new A.ak(Date.now(),0,!1))===D.ic){v=d.h9(new A.ak(Date.now(),0,!1))
v.toString
w.push(A.GU(v,d.c).toLowerCase())}return"\u2022 "+A.aW(d.b)+": "+D.c.L(w,", ")},
VZ(c7,c8,c9){var w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6=null,b7="kh\xe1ch s\u1ea1n",b8="homestay|homestays",b9="places to eat",c0="Ch\u01b0a c\xf3 th\xf4ng tin gi\xe1",c1="Price unavailable",c2={},c3=c9==null?C.ahp(c8):c9,c4=c8.Y(b7,!0)!=null||c8.W("hotel|hotels",!0)!=null,c5=c8.Y(b8,!0)!=null||c8.W(b8,!0)!=null,c6=c8.Y("c\xe0 ph\xea|cafe|caf\xea|tr\xe0 s\u1eefa|sinh t\u1ed1|qu\xe1n n\u01b0\u1edbc",!0)!=null||c8.W("coffee|cafe|cafes|bubble tea|smoothie",!0)!=null
$label0$0:{w="stay"===c7
if(w){if(c4&&!c5){v=$.d()
u=v.a===D.b?"hotels":b7
t=u
u=v
v=t}else{v=$.d()
u=v.a===D.b?"stays":"n\u01a1i \u1edf"
t=u
u=v
v=t}v=new A.c(v,u.a===D.b?"places to stay":"ch\u1ed7 \u1edf")
break $label0$0}if("eat"===c7){if(c6){v=$.d()
u=v.a===D.b?"places":"qu\xe1n"
t=u
u=v
v=t}else{v=$.d()
u=v.a===D.b?b9:"qu\xe1n \u0103n"
t=u
u=v
v=t}v=new A.c(v,u.a===D.b?b9:"qu\xe1n \u0103n")
break $label0$0}if("bike"===c7){v=$.d().a===D.b
u=v?"rentals":"ch\u1ed7 thu\xea xe"
u=new A.c(u,v?"motorbike rental":"thu\xea xe m\xe1y")
v=u
break $label0$0}v=B.aO5
break $label0$0}s=v.a
r=v.b
if($.d().a===D.b){$label1$1:{if(w&&c3===!0){v=B.a7G
break $label1$1}q="eat"===c7
if(q&&c3===!0){v=B.aqI
break $label1$1}if(w){v=B.aj8
break $label1$1}if(q){v=B.arg
break $label1$1}if("bike"===c7){v=B.afC
break $label1$1}v=B.ar1
break $label1$1}p=v}else{$label2$2:{if(w&&c3===!0){v=B.ajV
break $label2$2}o="eat"===c7
if(o&&c3===!0){v=B.a9m
break $label2$2}if(w){v=B.apU
break $label2$2}if(o){v=B.aj6
break $label2$2}if("bike"===c7){v=B.aqd
break $label2$2}v=B.afH
break $label2$2}p=v}v=C.ahj(c7,c8,c3,b6).a
n=v[0]
c2.a=null
u=v[3]
m=v[2]
c2.a=v[1]
l=c8.Y("r\u1ebb|r\u1ebb nh\u1ea5t|gi\xe1 r\u1ebb|gi\xe1 m\u1ec1m|b\xecnh d\xe2n|ti\u1ebft ki\u1ec7m|gi\xe1 th\u1ea5p",!0)!=null||c8.W("cheap|cheapest|budget|affordable|inexpensive",!0)!=null
v=!l
k=!v||c8.Y("gi\xe1|bao nhi\xeau|bao nhi\xeau ti\u1ec1n|chi ph\xed",!0)!=null||c8.W("price|prices|how much|cost|costs",!0)!=null
j=x.S
i=A.F(x.N,j)
for(h=A.cU(n,0,x.J),g=J.ai(h.a),h=h.b,f=new A.cC(g,h);f.q();){e=f.c
e=e>=0?new A.c(h+e,g.gE()):A.a2(A.b5())
i.p(0,e.b.a,e.a)}D.c.c0(n,new C.bg7(l,k,i))
if(n.length===0){v=c3===!0
u="App ch\u01b0a c\xf3 "+s
m="The app has no "+s
if(v){u+=" n\xe0o tr\xean \u0110\u1ea3o B\xe9. B\u1ea1n h\u1ecfi n\u01a1i b\u1ea1n \u1edf ho\u1eb7c ng\u01b0\u1eddi \u0111\xf3n \u1edf b\u1ebfn \u0111\u1ec3 \u0111\u01b0\u1ee3c gi\u1edbi thi\u1ec7u."
m+=" on \u0110\u1ea3o B\xe9 yet. Ask the place where you are staying or the people at the pier."
if($.d().a===D.b)u=m}else{u+=" n\xe0o nh\u01b0 b\u1ea1n h\u1ecfi. B\u1ea1n xem danh s\xe1ch \u0111\u1ea7y \u0111\u1ee7, ho\u1eb7c h\u1ecfi n\u01a1i b\u1ea1n \u1edf \u0111\u1ec3 \u0111\u01b0\u1ee3c gi\u1edbi thi\u1ec7u."
m+=" like that yet. See the full list, or ask the place where you are staying."
if($.d().a===D.b)u=m}return new C.bF(u,b6,C.H3(c7,v?b6:c3),D.p,B.a1,p,r,b6,b6)}d=(!v||k)&&D.c.b7(n,new C.bg8())?new A.C(n,new C.bg9(),A.J(n).i("C<1>")).gF(0):0
v=d>0
if(v){i=A.J(n).i("C<1>")
n=A.W(new A.C(n,new C.bga(),i),!0,i.i("E.E"))}a0=A.ca(n,0,A.cP(5,"count",j),A.J(n).c).cq(0)
if(c3==null||c7==="bike")a1=""
else{j=c3?" tr\xean \u0110\u1ea3o B\xe9":" tr\xean \u0110\u1ea3o L\u1edbn"
i=c3?" on \u0110\u1ea3o B\xe9":" on the main island"
a1=$.d().a===D.b?i:j}j=x.s
i=A.a([],j)
for(h=u.length,a2=0;a2<u.length;u.length===h||(0,A.z)(u),++a2){g=u[a2].a
f=g[1]
e=g[2]
a3=$.d()
if(!D.c.n(m,a3.a===D.b?e:f)){f=g[1]
g=g[2]
i.push(a3.a===D.b?g:f)}}a4=D.c.L(i,", ")
u=A.J(a0)
i=u.i("C<1>")
a5=A.W(new A.C(a0,new C.bgb(),i),!0,i.i("E.E"))
if(m.length!==0){a6="M\xecnh ch\u01b0a th\u1ea5y "+s+" n\xe0o"+a1+" ghi l\xe0 "+D.c.L(m,", ")+". B\u1ea1n xem c\xe1c n\u01a1i n\xe0y:"
a7="I do not see any "+s+a1+" listed "+D.c.L(m,", ")+". You can look at these:"
m=$.d()
if(m.a===D.b)a6=a7}else if(l&&a5.length!==0){m=D.c.gN(a5).x
if(m.length!==0&&!D.d.a7(m,"["))m=A.kc(m)
else m=$.d().a===D.b?c1:c0
a6="Gi\xe1 th\u1ea5p nh\u1ea5t ghi trong app l\xe0 "+m+", \u1edf "+A.aW(D.c.gN(a5).b)+"."
m=D.c.gN(a5).x
if(m.length!==0&&!D.d.a7(m,"["))m=A.kc(m)
else m=$.d().a===D.b?c1:c0
a7="The lowest price in the app is "+m+", at "+A.aW(D.c.gN(a5).b)+"."
m=$.d()
if(m.a===D.b)a6=a7}else if(k&&a5.length!==0){a8=D.c.gN(a5).gWd()
m=A.a([],x.T)
for(i=a5.length,a2=0;a2<a5.length;a5.length===i||(0,A.z)(a5),++a2){a9=a5[a2]
if(a9.gWd()===a8)m.push(A.lN(a9.x))}i=x.g
b0=A.W(new A.iU(m,i),!0,i.i("E.E"))
i=A.J(b0).i("a0<1,k>")
b1=new A.a0(b0,new C.bgc(),i).dl(0,new C.bgd())
b2=new A.a0(b0,new C.bge(),i).dl(0,new C.bgf())
i=new C.bgh()
m=b1===b2?"":A.j(i.$1(b1))+" \u2013 "
b3=A.kc(m+A.j(i.$1(b2))+"\u0111 / "+a8)
if(a1.length===0){m="Gi\xe1 ghi trong app: "+b3+"."
i="Prices in the app: "+b3+"."
h=$.d()
a6=h.a===D.b?i:m
m=h}else{m="Gi\xe1 "+s+a1+" ghi trong app: "+b3+"."
i="Prices"+a1+" in the app: "+b3+"."
h=$.d()
a6=h.a===D.b?i:m
m=h}}else{m=s[0]
i=D.d.bT(s,1)
h=a4.length!==0
if(h)g=" "+a4
else{g=c2.a
g=g!=null?" m\u1edf c\u1eeda l\xfac \u0111\xf3":" c\xf3 trong app"}a6=m.toUpperCase()+i+a1+g+":"
if(h)h=" "+a4
else{h=c2.a
h=h!=null?" open at that time":" in the app"}a7=m.toUpperCase()+i+a1+h+":"
m=$.d()
if(m.a===D.b)a6=a7}b4=n.length-a0.length
u=new A.a0(a0,new C.bgg(c2),u.i("a0<1,h>")).L(0,"\n")
if(b4>0){i=""+b4
h="C\xf2n "+i+" n\u01a1i n\u1eefa trong danh s\xe1ch."
i+=" more in the full list."
i="\n\n"+(m.a===D.b?i:h)}else i=""
if(v){v=""+d
h="C\xf2n "+v+" n\u01a1i ch\u01b0a c\xf3 gi\xe1 trong app, b\u1ea1n g\u1ecdi h\u1ecfi th\xeam."
v+=" more without a price in the app yet, please ask them."
v="\n\n"+(m.a===D.b?v:h)}else v=""
h=m.a===D.b?y.V:"Gi\xe1 \u0111\u1ec3 tham kh\u1ea3o, n\xean g\u1ecdi h\u1ecfi l\u1ea1i tr\u01b0\u1edbc."
g=C.H3(c7,c3)
j=A.a([],j)
b5=C.bmp(c7,c7==="bike"||c7==="tour"?b6:c3)
if(b5!=null)j.push(b5)
if(c7==="stay")j.push("/trip/edit")
f=A.a([],x.n)
if(a0.length===1){e=D.c.gbS(a0).f
e=e.length!==0&&!D.d.a7(e,"[")}else e=!1
if(e){e="G\u1ecdi "+D.c.gbS(a0).f
a3="Call "+D.c.gbS(a0).f
m=m.a===D.b?a3:e
f.push(new A.fN(m,D.c.gbS(a0).f))}return new C.bF(a6+"\n\n"+u+i+v,h,g,j,f,p,r,b6,b6)},
bmQ(d){var w,v,u,t,s,r,q=A.a([],x.x)
for(w=x.J,v=0;v<2;++v){u=D.or[v]
t=$.by()
s=t.e
if(s==null){r=A.jg(t.H0(),!1,w)
r.$flags=3
t=t.e=r}else t=s
D.c.u(q,new A.C(t,new C.bhJ(d,u),A.J(t).i("C<1>")))}return q},
byq(d,e,f,g){var w,v,u=null,t=C.bmQ(d),s=A.ca(t,0,A.cP(5,"count",x.S),A.J(t).c).cq(0),r=t.length===1?A.d8(D.c.gbS(t).a):u,q=new A.a0(s,new C.bhK(),A.J(s).i("a0<1,h>")).L(0,"\n"),p=r==null?"/map?layer="+d:"/map?point="+r.a,o=A.a([],x.n)
if(s.length===1){w=D.c.gbS(s).f
w=w.length!==0&&!D.d.a7(w,"[")}else w=!1
if(w){w="G\u1ecdi "+D.c.gbS(s).f
v="Call "+D.c.gbS(s).f
if($.d().a===D.b)w=v
o.push(new A.fN(w,D.c.gbS(s).f))}return new C.bF(e+"\n\n"+q,g,p,D.p,o,f,u,u,u)},
bRU(){var w,v=null,u=$.d(),t=A.a([u.a===D.b?"Where can I rent a motorbike?":"Thu\xea xe m\xe1y \u1edf \u0111\xe2u?"],x.s),s=C.bmQ("fuel")
if(s.length>1||D.c.b7(s,new C.bdP())){u=u.a===D.b
w=u?"Fuel stations in the app:":"Tr\u1ea1m x\u0103ng c\xf3 trong app:"
return C.byq("fuel",w,t,u?"Fill up before you ride around the island.":"N\xean \u0111\u1ed5 \u0111\u1ee7 x\u0103ng tr\u01b0\u1edbc khi \u0111i v\xf2ng \u0111\u1ea3o.")}return new C.bF(u.a===D.b?"There is a fuel station on the main island, by the junction northeast of H\xf2n Vung mountain. Fill up before you ride around the island.":"C\xf3 c\xe2y x\u0103ng tr\xean \u0110\u1ea3o L\u1edbn, c\u1ea1nh ng\xe3 ba ph\xeda \u0111\xf4ng b\u1eafc n\xfai H\xf2n Vung. N\xean \u0111\u1ed5 \u0111\u1ee7 x\u0103ng tr\u01b0\u1edbc khi \u0111i v\xf2ng \u0111\u1ea3o.",v,"/map?point=util_fuel",D.p,B.a1,t,v,v,v)},
H5(d){var w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h
for(w=$.by().gbI(),v=w.length,u=x.N,t=null,s=0,r=0;r<v;++r){q=w[r]
p=q.b
if($.d().a===D.b){o=D.ah.h(0,p)
if(o==null)o=p}else o=p
o=A.du([p,o],u)
p=o.$ti
n=new A.js(o,o.r,p.i("js<1>"))
n.c=o.e
p=p.c
for(;n.q();){o=n.d
if(o==null)o=p.a(o)
o=D.d.iY(o.toLowerCase(),A.a7("[^0-9a-z\xe0-\u1ef9\u0111]+",!0,!1,!1))
m=A.J(o).i("C<1>")
l=A.W(new A.C(o,new C.bg1(),m),!0,m.i("E.E"))
m=A.J(l)
o=m.i("C<1>")
k=A.W(new A.C(l,new C.bg2(),o),!0,o.i("E.E"))
o=k.length
if(o===0)continue
if(o===1&&J.bQ(D.c.gbS(k))<5){o=D.c.eH(l,D.c.gbS(k))-1<0?0:D.c.eH(l,D.c.gbS(k))-1
j=new A.eF(l,o,null,m.i("eF<1>"))
j.ka(l,o,null,m.c)
i=j.iT(0,2).L(0," ")}else i=D.c.L(k," ")
h=i.length
if(h>s)o=d.Y(i,!0)!=null||d.W(A.fg(i),!0)!=null
else o=!1
if(o){s=h
t=q}}}return t},
bT8(a2,a3){var w,v,u,t,s,r,q,p,o,n,m,l,k,j=A.aW(a2.b),i=a2.h9(new A.ak(Date.now(),0,!1)),h=a3.Y("s\u1ed1 \u0111i\u1ec7n tho\u1ea1i|\u0111i\u1ec7n tho\u1ea1i|li\xean h\u1ec7|g\u1ecdi|s\u1ed1|zalo|hotline",!0)!=null||a3.W("phone|phone number|number|contact|call",!0)!=null,g=a3.Y("m\u1edf c\u1eeda|\u0111\xf3ng c\u1eeda|m\u1ea5y gi\u1edd|gi\u1edd|c\xf2n m\u1edf",!0)!=null||a3.W("open|close|closed|opening hours|hours|what time",!0)!=null,f=a3.Y("gi\xe1|bao nhi\xeau|bao nhi\xeau ti\u1ec1n|ti\u1ec1n",!0)!=null||a3.W("price|prices|how much|cost",!0)!=null,e=$.d().a===D.b?"not in the app yet":"ch\u01b0a c\xf3 trong app",d=A.a([],x.d),a0=a2.c,a1=B.uF.h(0,a0)
if(a1==null)a1=B.ua
w=a1.length
v=a0==="eat"
u=0
for(;u<w;++u){t=a1[u]
s=t.a
r=s[4]
q=s[0]
if(a3.Y(r,!0)!=null||a3.W(q,!0)!=null)s=!(v&&D.d.a7(s[4],"h\u1ea3i s\u1ea3n"))
else s=!1
if(s)d.push(t)}if(d.length===0)p=h||g||f||a2.r.length===0?"":a2.w0(a2.r)+"\n\n"
else p=new A.a0(d,new C.bg3(a2),x.c4).L(0," ")+"\n\n"
d=$.d()
a1=d.a===D.b?"Phone":"\u0110i\u1ec7n tho\u1ea1i"
w=a2.f
v=w.length!==0
s=v&&!D.d.a7(w,"[")?w:e
s=A.a([new A.c(h,a1+": "+s)],x.A)
if(!D.c.n(D.bT,a0)){a1=d.a===D.b
r=a1?"Guide price":"Gi\xe1 tham kh\u1ea3o"
q=a2.x
o=q.length!==0
if(o&&!D.d.a7(q,"["))if(o&&!D.d.a7(q,"["))a1=A.kc(q)
else a1=a1?"Price unavailable":"Ch\u01b0a c\xf3 th\xf4ng tin gi\xe1"
else a1=e
s.push(new A.c(f,r+": "+a1))}a1=d.a===D.b?"Hours":"Gi\u1edd"
r=a2.y
r=r.length!==0&&!D.d.a7(r,"[")?a2.gmr():e
s.push(new A.c(g,a1+": "+r))
a1=d.a===D.b?"Address":"\u0110\u1ecba ch\u1ec9"
s.push(new A.c(!1,a1+": "+A.aW(a2.e)))
a1=x.a5
r=A.W(new A.C(s,new C.bg4(),a1),!0,x.as)
D.c.u(r,new A.C(s,new C.bg5(),a1))
a1=i==null?"":" ("+A.GU(i,a0).toLowerCase()+")"
r=new A.a0(r,new C.bg6(),A.J(r).i("a0<1,h>")).L(0,"\n")
s=d.a===D.b?"Please call to check before you go.":"N\xean g\u1ecdi h\u1ecfi l\u1ea1i tr\u01b0\u1edbc khi \u0111\u1ebfn."
q=a2.a
o=x.s
n=A.a([],o)
m=A.d8(q)
if(m!=null)n.push("/map?point="+m.a)
if(a0==="stay")n.push("/trip/edit")
l=A.a([],x.n)
if(v&&!D.d.a7(w,"[")){v="G\u1ecdi "+w
k="Call "+w
l.push(new A.fN(d.a===D.b?k:v,w))}if(d.a===D.b){$label0$0:{if("stay"===a0){d="Places to stay"
break $label0$0}if("eat"===a0){d="Places to eat"
break $label0$0}if("bike"===a0){d="Motorbike rental"
break $label0$0}if("pharmacy"===a0){d="Emergency numbers"
break $label0$0}if("fuel"===a0){d="Where can I rent a motorbike?"
break $label0$0}d="\u0110\u1ea3o B\xe9 tour"
break $label0$0}o=A.a([d,"Ferry times today"],o)
d=o}else{$label1$1:{if("stay"===a0){d="Ch\u1ed7 \u1edf kh\xe1c"
break $label1$1}if("eat"===a0){d="Qu\xe1n \u0103n kh\xe1c"
break $label1$1}if("bike"===a0){d="Ch\u1ed7 thu\xea xe kh\xe1c"
break $label1$1}if("pharmacy"===a0){d="S\u1ed1 kh\u1ea9n c\u1ea5p"
break $label1$1}if("fuel"===a0){d="Thu\xea xe m\xe1y \u1edf \u0111\xe2u?"
break $label1$1}d="Tour kh\xe1c"
break $label1$1}o=A.a([d,"L\u1ecbch t\xe0u h\xf4m nay"],o)
d=o}return new C.bF(p+j+a1+":\n\n"+r,s,"/place/"+q,n,l,d,j,null,null)},
bP3(d){var w,v,u,t,s=A.aA(x.N),r=B.auq.h(0,d.a)
if(r!=null)s.u(0,A.a(r.split("|"),x.s))
w=d.b
s.H(0,w.toLowerCase())
s.H(0,D.d.ff(w.toLowerCase(),A.a7("^(n\xfai|m\u1ed9 v\xe0 nh\xe0 th\u1edd|m\u1ed9 v\xe0 \u0111\u1ec1n th\u1edd) ",!0,!1,!1),""))
s.H(0,A.fg(D.c.gN(d.CW.a.split(" ("))))
for(w=d.ch,v=w.length,u=0;u<v;++u){t=w[u]
if(!B.aSS.n(0,t))s.H(0,t)}return s.L(0,"|")},
w_(d){var w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f=A.F(x.N,x.B)
for(w=$.cq().gbI(),v=w.length,u=0;u<v;++u){t=w[u]
f.p(0,t.a,t)}s=A.a([],x.c)
r=new C.bdZ(d,s)
for(u=0;u<49;++u){q=D.bF[u]
p=C.bP3(q)
r.$3(q.a,p,p)}for(w=B.HG.gbK(),w=w.gV(w);w.q();){v=w.gE()
o=v.a
if(f.aj(o)){v=v.b
r.$3(o,v.a,v.b)}}for(w=$.cq().gbI(),v=w.length,u=0;u<v;++u){t=w[u]
o=t.a
if(A.dA(o)==null&&!B.HG.aj(o)&&A.VY(t)==null)r.$3(o,t.b,A.fg(t.gdm()))}D.c.c0(s,new C.bdW())
n=A.aA(x.S)
m=A.a([],x.i)
for(w=s.length,v=n.gkt(n),o=x.X,u=0;u<s.length;s.length===w||(0,A.z)(s),++u){l={}
k=s[u]
l.a=null
l.a=k.a
j=k.b
k=A.a([],o)
for(i=j.b,h=j.a,g=0;g<i;++g)k.push(h+g)
if(D.c.b7(k,v)||D.c.b7(m,new C.bdX(l)))continue
n.u(0,k)
k=l.a
m.push(new C.kw(k,A.dA(k),f.h(0,l.a),h,j.c))}D.c.c0(m,new C.bdY())
return m},
AA(d){return d<1000?""+D.e.aA(d/50)*50+" m":A.i6(d)},
AB(d){var w=D.h.aM(d.a,1e6)/60,v=w<1?1:D.e.aA(w),u=$.d().a===D.b?"min":"ph\xfat"
return""+v+" "+u},
blP(d,e){var w,v=null,u=d.c,t=u==null
if((t?v:u.d)!=null){w=e.c
w=(w==null?v:w.d)==null||d.goA()!==e.goA()}else w=!0
if(w)u=v
else{u=t?v:u.d
u.toString
t=e.c
t=t==null?v:t.d
t.toString
t=A.a0i(u,t,D.f7)
u=t}return u},
bbd(){var w=$.cq().gbI()
return new C.kw("sight_cang",null,A.cy(new A.C(w,new C.bbe(),A.J(w).i("C<1>"))),0,0)},
bm9(d,e){var w,v,u,t,s,r,q,p,o,n=null,m=$.d(),l=m.a===D.b?B.Cb:B.Bv
if(d.goA()!==e.goA()){w=d.ged()+" v\xe0 "+e.ged()+" n\u1eb1m \u1edf hai \u0111\u1ea3o kh\xe1c nhau, ph\u1ea3i \u0111i ca n\xf4. Ca n\xf4 \u0111i t\u1eeb c\u1ea3ng B\u1ebfn \u0110\xecnh."
v=d.ged()+" and "+e.ged()+" are on two different islands, so you need a boat. Boats leave from B\u1ebfn \u0110\xecnh port."
m=m.a===D.b?v:w
return new C.bF(m,n,"/sight/sight_daobe",D.p,B.a1,l,e.ged(),n,n)}u=C.blP(d,e)
if(u==null){w=d.c
t=(w==null?n:w.d)==null?d:e
w=t.ged()
v=t.b
s=v==null
if(s)r=""
else{r=v.d
q=v.CW.c
r=" N\u01a1i n\xe0y \u1edf: "+(m.a===D.b?q:r)+"."}r="M\xecnh ch\u01b0a c\xf3 v\u1ecb tr\xed ch\xednh x\xe1c c\u1ee7a "+w+" tr\xean b\u1ea3n \u0111\u1ed3, n\xean ch\u01b0a t\xednh \u0111\u01b0\u1ee3c \u0111\u01b0\u1eddng \u0111i."+r
w=t.ged()
if(s)v=""
else{q=v.d
v=v.CW.c
v=" It is here: "+(m.a===D.b?v:q)+"."}v="I do not have the exact position of "+w+" on the map yet, so I cannot work out the way."+v
m=m.a===D.b?v:r
w=s?"/map":"/sight/"+t.a
return new C.bF(m,n,w,D.p,B.a1,l,t.ged(),n,n)}w=d.c
w=w==null?n:w.d
w.toString
v=e.c
v=v==null?n:v.d
v.toString
p=A.a0i(w,v,D.pL)
v=d.ged()
w=e.ged()
s=C.AA(u.gnj())
r=C.AB(u.gmn())
q=p!=null
o=q&&p.gnj()<2500?", \u0111i b\u1ed9 ch\u1eebng "+C.AB(p.gmn()):""
o="T\u1eeb "+v+" t\u1edbi "+w+" kho\u1ea3ng "+s+" theo \u0111\u01b0\u1eddng tr\xean \u0111\u1ea3o, xe m\xe1y ch\u1ea1y ch\u1eebng "+r+o+"."
r=C.AA(u.gnj())
s=d.ged()
w=e.ged()
v=C.AB(u.gmn())
q=q&&p.gnj()<2500?" or "+C.AB(p.gmn())+" on foot":""
q="It is about "+r+" by road from "+s+" to "+w+", around "+v+" by motorbike"+q+"."
w=m.a===D.b?q:o
if(u.gye()>60){v="\u0110o\u1ea1n cu\u1ed1i ph\u1ea3i xu\u1ed1ng xe \u0111i b\u1ed9 ch\u1eebng "+C.AA(u.gye())+"."
s="You walk the last "+C.AA(u.gye())+" or so."
if(m.a===D.b)v=s}else v=n
s=e.ged()
m=m.a===D.b?"how far":"bao xa"
return new C.bF(w,v,"/map?point="+e.a,D.p,B.a1,l,s,m,n)},
byu(d){var w,v,u,t,s,r,q,p,o=null,n=d.a
if(n==="sight_daobe"||n==="port_daobe")return C.bcV(!1)
w=d.c
if((w==null?o:w.d)==null)return C.bm9(C.bbd(),d)
v=n==="sight_cang"?o:C.blP(C.bbd(),d)
if(v==null){w=d.ged()+" c\xf3 tr\xean b\u1ea3n \u0111\u1ed3 c\u1ee7a app."
u=d.ged()+" is on the map in the app."
t=$.d()
if(t.a===D.b)w=u
u=t}else{w="T\u1eeb c\u1ea3ng B\u1ebfn \u0110\xecnh t\u1edbi "+d.ged()+" kho\u1ea3ng "+C.AA(v.gnj())+", xe m\xe1y ch\u1ea1y ch\u1eebng "+C.AB(v.gmn())+"."
u="From B\u1ebfn \u0110\xecnh port to "+d.ged()+" it is about "+C.AA(v.gnj())+", around "+C.AB(v.gmn())+" by motorbike."
t=$.d()
if(t.a===D.b)w=u
u=t}t=u.a===D.b
s=t?'Tap the button below and choose "Directions". The map guides you from where you are and also works offline.':'B\u1ea5m n\xfat b\xean d\u01b0\u1edbi r\u1ed3i ch\u1ecdn "Ch\u1ec9 \u0111\u01b0\u1eddng", b\u1ea3n \u0111\u1ed3 d\u1eabn t\u1eeb ch\u1ed7 b\u1ea1n \u0111ang \u0111\u1ee9ng, m\u1ea5t m\u1ea1ng v\u1eabn d\xf9ng \u0111\u01b0\u1ee3c.'
r=d.b
if(r==null)t=o
else t=t?r.CW.w:r.ay
r=A.a([],x.n)
q=n==="health_center"
if(q)r.push(C.VJ())
if(q)r.push(C.ti())
q=u.a===D.b?B.BV:B.BR
p=d.ged()
u=u.a===D.b?"how do I get to":"\u0111\u01b0\u1eddng \u0111i th\u1ebf n\xe0o"
return new C.bF(w+" "+s,t,"/map?point="+n,D.p,r,q,p,u,o)},
bxY(d){var w,v,u,t,s,r,q,p,o,n=d.c,m=n.w
m=m.length!==0?m:""
w=n.gdm()
v=D.d.ff(n.grg(),A.a7(" (T\xean ghi theo|The name is from|Name from) OpenStreetMap\\.",!0,!1,!1),"")
if(n.x.length===0)u=""
else{u=$.d().a===D.b?"Hours":"Gi\u1edd m\u1edf c\u1eeda"
u="\n\n"+u+": "+n.gmr()}t=m.length===0
if(t)s=""
else s="\n\n"+($.d().a===D.b?"Phone":"\u0110i\u1ec7n tho\u1ea1i")+": "+m
r=n.a
if(r==="shop_market")q="\n\n"+($.d().a===D.b?"It sells fresh seafood, vegetables, garlic and shallots. Go early and ask local people about the hours.":"Ch\u1ee3 b\xe1n h\u1ea3i s\u1ea3n t\u01b0\u01a1i, rau, t\u1ecfi, h\xe0nh. N\xean \u0111i s\xe1ng s\u1edbm v\xe0 h\u1ecfi ng\u01b0\u1eddi d\xe2n gi\u1edd h\u1ecdp ch\u1ee3.")
else q=""
p=A.a([],x.n)
if(r==="health_center")p.push(C.VJ())
if(!t){t="G\u1ecdi "+m
o="Call "+m
p.push(new A.fN($.d().a===D.b?o:t,m))}t=$.d().a===D.b?B.Cb:B.Bv
return new C.bF(w+": "+v+u+s+q,null,"/map?point="+r,D.p,p,t,d.ged(),null,null)},
blY(d){var w,v,u,t,s,r,q,p,o,n,m,l=$.bV(),k=A.lN(l.bs("boat_fare"))
if(k==null)return $.d().a===D.b?"The app does not have the fare for the boat alone yet. Ask at the pier or call B\u1ebfn \u0110\xecnh port.":"App ch\u01b0a c\xf3 gi\xe1 v\xe9 ca n\xf4 \u0111i l\u1ebb. B\u1ea1n h\u1ecfi \u1edf b\u1ebfn ho\u1eb7c g\u1ecdi c\u1ea3ng B\u1ebfn \u0110\xecnh."
w=d==null?1:d
v=A.lN(l.bs("boat_return"))
if(v==null){l=k.b
v=new A.mM(k.a*2,l*2)}l=k.b
u=k.a
t=l===u
s=t?A.aY(l):A.aY(l)+" \u2013 "+A.aY(u)
r=w>1
q=r?" "+w+" ng\u01b0\u1eddi":""
p=v.b*w
o=v.a*w
n=p===o
m=n?A.aY(p):A.aY(p)+" \u2013 "+A.aY(o)
m="V\xe9 ca n\xf4 "+s+" m\u1ed9t ng\u01b0\u1eddi m\u1ed9t l\u01b0\u1ee3t. Kh\u1ee9 h\u1ed3i"+q+": "+m+"."
l=t?A.aY(l):A.aY(l)+" \u2013 "+A.aY(u)
u=r?" for "+w+" people":""
t=n?A.aY(p):A.aY(p)+" \u2013 "+A.aY(o)
t="The boat is "+l+" per person one way. Return"+u+": "+t+"."
return $.d().a===D.b?t:m},
bwV(d){var w,v,u,t,s,r="Ch\u01b0a c\xf3 th\xf4ng tin gi\xe1",q="Price unavailable",p=A.fh("t1")
if(p!=null){w=p.x
w=!(w.length!==0&&!D.d.a7(w,"["))}else w=!0
if(w)return null
w=p.b
v=A.aW(w)
u=p.x
t=u.length!==0
if(t&&!D.d.a7(u,"["))s=A.kc(u)
else s=$.d().a===D.b?q:r
s=v+" "+s+" l\xe0 gi\xe1 tour: g\u1ed3m ca n\xf4 kh\u1ee9 h\u1ed3i v\xe0 \u0111i ch\u01a1i, v\u1ec1 trong ng\xe0y."
w=A.aW(w)
if(t&&!D.d.a7(u,"["))v=A.kc(u)
else v=$.d().a===D.b?q:r
v=w+", "+v+", is a tour price: it includes the boat both ways and activities, and returns the same day."
w=$.d().a===D.b
v=w?v:s
if(d)w=w?" If you stay the night, ask for the boat ticket alone.":" Ng\u1ee7 l\u1ea1i th\xec h\u1ecfi v\xe9 ca n\xf4 ri\xeang."
else w=""
return v+w},
bcV(d){var w,v,u,t,s,r,q,p=null,o=C.bwV(!1)
if(A.lN($.bV().bs("boat_fare"))!=null||A.AH()!=null)w=p
else w=$.d().a===D.b?"VnExpress (July 2026) says about 80,000\u2013100,000 VND return. Boats go out from 7:00 to about 11:20 and come back from 10:00 to 14:20. Please check at the pier.":"VnExpress (7/2026) ghi v\xe9 kho\u1ea3ng 80.000\u2013100.000\u0111 kh\u1ee9 h\u1ed3i. Ca n\xf4 ra t\u1eeb 7 gi\u1edd \u0111\u1ebfn kho\u1ea3ng 11 gi\u1edd 20, v\u1ec1 t\u1eeb 10 gi\u1edd \u0111\u1ebfn 14 gi\u1edd 20. B\u1ea1n h\u1ecfi l\u1ea1i \u1edf b\u1ebfn."
v=x.s
u=A.a([],v)
if(d)u.push(C.blY(p))
if(d&&w!=null)u.push(w)
if(d&&o!=null)u.push(o)
t="Sang \u0110\u1ea3o B\xe9 b\u1eb1ng ca n\xf4, \u0111i t\u1eeb c\u1ea3ng B\u1ebfn \u0110\xecnh tr\xean \u0110\u1ea3o L\u1edbn, kho\u1ea3ng 30 ph\xfat. "+(A.AH()==null?"":A.j(A.AH())+" ")+"Gi\u1edd ca n\xf4 thay \u0111\u1ed5i theo m\xf9a v\xe0 th\u1eddi ti\u1ebft, h\u1ecfi \u1edf b\u1ebfn t\u1eeb h\xf4m tr\u01b0\u1edbc."
s="You get to \u0110\u1ea3o B\xe9 by speedboat from B\u1ebfn \u0110\xecnh port on the main island, in about 30 minutes. "+(A.AH()==null?"":A.j(A.AH())+" ")+"Boat times change with the season and weather, so ask at the pier the day before."
r=$.d()
u.push(r.a===D.b?s:t)
t=!d
if(t&&w!=null)u.push(w)
if(t)u.push(C.blY(p))
if(t&&o!=null)u.push(o)
u=D.c.L(u,"\n\n")
t=r.a===D.b?"Boats stop when the sea is rough. Ask what time the boats go back, and bring cash.":"Bi\u1ec3n \u0111\u1ed9ng th\xec ca n\xf4 ngh\u1ec9. Nh\u1edb h\u1ecfi gi\u1edd ca n\xf4 v\u1ec1 v\xe0 mang ti\u1ec1n m\u1eb7t."
v=A.a(["/map?point=sight_cang",C.H3("stay",!0)],v)
s=A.a([C.GV()],x.n)
r=r.a===D.b
q=r?B.apX:B.abM
return new C.bF(u,t,"/sight/sight_daobe",v,s,q,"\u0110\u1ea3o B\xe9",r?"how do I get to":"\u0111\u01b0\u1eddng \u0111i th\u1ebf n\xe0o",p)},
aha(d){var w,v,u,t,s,r
if(d.Y("d\u1ed1c|c\xf3 d\u1ed1c|kh\xf3 \u0111i|d\u1ec5 \u0111i|\u0111\u01b0\u1eddng x\u1ea5u",!0)!=null||d.W("steep|hard to ride",!0)!=null)return B.aE2
for(w=B.uH.gbK(),w=w.gV(w),v=null,u=0;w.q();){t=w.gE()
s=t.b.a
r=d.Y(s[3],!0)
if(r==null)r=$.d().a===D.b?d.W(s[2],!0):null
if(r!=null&&r.c>u){v=t.a
u=r.c}}return v==null?null:new A.Sm(v,u)},
byc(a5,a6){var w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e=null,d="\n\n",a0=a5.b,a1=a5.CW,a2=a1.a,a3=$.d(),a4=D.c.gN((a3.a===D.b?a2:a0).split(" ("))
a0=a5.a
a2=$.cq().gbI()
w=new C.kw(a0,a5,A.cy(new A.C(a2,new C.bh4(a5),A.J(a2).i("C<1>"))),0,0)
v=new C.bh7(a5)
u=new C.bh6()
t=new C.bh2()
a2=a3.a===D.b
s=a2?a1.w:a5.ay
r=a5.e
q=a1.d
a2=a2?q:r
p=x.s
a2=A.a([a2],p)
o=a3.a===D.b?a1.r:a5.ax
if(o!=null){n="N\xean \u0111\u1ebfn l\xfac: "+A.j(u.$1(o))+"."
m="Best time: "+A.j(u.$1(o))+"."
a2.push(a3.a===D.b?m:n)}n=a3.a===D.b
if((n?a1.f:a5.r).length!==0)a2.push(t.$1(n?a1.f:a5.r))
l=D.c.L(a2,d)
k=new C.bh9(a4)
a2=a3.a===D.b?a1.f:a5.r
j=new A.C(a2,new C.bh5(),A.J(a2).i("C<1>")).L(0," ")
$label1$1:{a2=a6==null
if(a2){a1=l
break $label1$1}if(B.xa===a6){n=A.a([],p)
a1=a3.a===D.b?a1.e:a5.f
a3=a1.length
i=0
for(;i<a3;++i){h=a1[i]
m=A.a7("\\d+ ?(m|km|ha|hectares?|t\u1ea7ng|m\xb2|km\xb2)(?![a-z\xe0-\u1ef9])",!0,!1,!1)
if(m.b.test(h))n.push(h)}$label2$2:{if(n.length<=0){a1=A.j(k.$2("s\u1ed1 \u0111o","the size"))
a3=$.d().a===D.b?q:r
a3=a1+"\n\n"+a3
a1=a3
break $label2$2}a1=a4+":\n\n"+A.j(t.$1(n))
break $label2$2}break $label1$1}if(B.xb===a6){a1=v.$1(D.aV)
if(a1==null)a1=v.$1(D.cx)
if(a1==null)a1=A.j(k.$2("ph\u1ea7n l\u1ecbch s\u1eed","the history"))+"\n\n"+l
break $label1$1}if(B.xc===a6){a1=v.$1(D.aC)
if(a1==null)a1=v.$1(D.aV)
if(a1==null)a1=A.j(k.$2("chuy\u1ec7n k\u1ec3","a story"))+"\n\n"+l
break $label1$1}if(B.xd===a6){a1=v.$1(D.cx)
if(a1==null)a1=v.$1(D.aV)
if(a1==null)a1=l
break $label1$1}if(B.qq===a6){r=A.a([a3.a===D.b?q:r],p)
g=v.$1(D.az)
if(g!=null)r.push(g)
if((a3.a===D.b?a1.e:a5.f).length!==0&&v.$1(D.az)==null)r.push(t.$1(a3.a===D.b?a1.e:a5.f))
a1=D.c.L(r,d)
break $label1$1}if(B.xe===a6){r=a3.a===D.b
if((r?a1.r:a5.ax)==null){a1=A.j(k.$2("gi\u1edd \u0111\u1eb9p nh\u1ea5t","the best time"))
a3=a3.a===D.b?"Early morning or late afternoon is usually cooler.":"S\xe1ng s\u1edbm ho\u1eb7c chi\u1ec1u mu\u1ed9n th\u01b0\u1eddng m\xe1t h\u01a1n."
a3=a1+" "+a3
a1=a3}else{r=r?a1.r:a5.ax
r.toString
r="N\xean \u0111\u1ebfn "+a4+" l\xfac: "+A.j(u.$1(r))+"."
a1=a3.a===D.b?a1.r:a5.ax
a1.toString
a1="Best time for "+a4+": "+A.j(u.$1(a1))+"."
a1=a3.a===D.b?a1:r}break $label1$1}if(B.qr===a6){a1=A.j(k.$2("gi\u1edd m\u1edf c\u1eeda","the opening hours"))
if(j.length===0)a3=a3.a===D.b?"Ask the place where you are staying before you go.":"B\u1ea1n h\u1ecfi n\u01a1i \u0111ang \u1edf tr\u01b0\u1edbc khi \u0111i."
else a3=j
a3=a1+" "+a3
a1=a3
break $label1$1}if(B.mm===a6){a1="M\xecnh ch\u01b0a c\xf3 th\xf4ng tin v\xe9 v\xe0o "+a4+"."
r="I do not have information about an entrance fee for "+a4+"."
a3=a3.a===D.b
if(a3)a1=r
a3=a3?"Ask the people in charge when you arrive, and bring cash.":"B\u1ea1n h\u1ecfi ng\u01b0\u1eddi tr\xf4ng coi khi t\u1edbi, v\xe0 mang s\u1eb5n ti\u1ec1n m\u1eb7t."
a3=a1+" "+a3
a1=a3
break $label1$1}if(B.qs===a6){if(s==null){r="App ch\u01b0a ghi l\u1ec7nh c\u1ea5m n\xe0o \u1edf "+a4+". B\u1ea1n l\xe0m theo bi\u1ec3n b\xe1o v\xe0 ng\u01b0\u1eddi c\xf3 tr\xe1ch nhi\u1ec7m t\u1ea1i ch\u1ed7."
q="The app has no notice of a ban at "+a4+". Follow the signs and the people in charge there."
a3=a3.a===D.b
if(a3)r=q
if((a3?a1.f:a5.r).length===0)a1=""
else a1="\n\n"+A.j(t.$1(a3?a1.f:a5.r))
a1=r+a1}else a1=s
break $label1$1}if(B.qt===a6){a1=C.bws(w,a5)
break $label1$1}if(B.qo===a6){n=A.a([],p)
m=a3.a===D.b
if((m?a1.f:a5.r).length!==0)n.push(a4+":\n\n"+A.j(t.$1(m?a1.f:a5.r)))
else n.push(m?q:r)
n.push(a3.a===D.b?"Only swim where other people are, and ask local people where it is safe that day. Do not swim in big waves.":"Ch\u1ec9 t\u1eafm \u1edf b\xe3i c\xf3 ng\u01b0\u1eddi, v\xe0 h\u1ecfi ng\u01b0\u1eddi d\xe2n ch\u1ed7 n\xe0o t\u1eafm \u0111\u01b0\u1ee3c h\xf4m \u0111\xf3. Kh\xf4ng t\u1eafm khi s\xf3ng l\u1edbn.")
a1=D.c.L(n,d)
break $label1$1}if(B.qp===a6){r=A.a([C.bws(w,a5)],p)
a3=a3.a===D.b
if((a3?a1.f:a5.r).length!==0)r.push(t.$1(a3?a1.f:a5.r))
a1=D.c.L(r,d)
break $label1$1}if(B.ml===a6||B.i9===a6){a1=""
break $label1$1}a1=e}if(a6===B.mm&&a0==="sight_daobe")return C.bcV(!0)
if(a6===B.ml)return C.byu(w)
if(a6===B.i9)return C.bm9(C.bbd(),w)
a3=a6===B.qs&&s!=null
r=w.c
q=r==null
f=(q?e:r.d)==null?e:C.bP6(w)
a3=!a3?s:e
n=A.W(C.bPc(a0),!0,x.N)
if(a0==="sight_daobe")n.push(C.H3("stay",!0))
m=$.d()
if(m.a===D.b){p=A.a([],p)
r=(q?e:r.d)!=null
if(r)p.push("How do I get to "+a4+"?")
if(f!=null)p.push(f)
p.push("What should I see on the island?")
r=p}else{p=A.a([],p)
if((q?e:r.d)!=null)p.push("\u0110\u01b0\u1eddng \u0111\u1ebfn "+a4)
if(f!=null)p.push(f)
p.push("\u0110i \u0111\xe2u tr\xean \u0111\u1ea3o?")
r=p}if(a2)a2=e
else{a2=B.uH.h(0,a6).a[0]
q=B.uH.h(0,a6).a[1]
if(m.a===D.b)a2=q}return new C.bF(a1,a3,"/sight/"+a0,n,B.a1,r,a4,a2,e)},
bws(d,e){var w,v=C.blP(C.bbd(),d),u=d.ged(),t=e.d,s=e.CW.c,r=$.d(),q=r.a===D.b?s:t
q=u+" \u1edf: "+q+"."
u=d.ged()
w=r.a===D.b
if(w)t=s
t=u+" is here: "+t+"."
u=w?t:q
if(v==null)t=""
else{t=" T\u1eeb c\u1ea3ng B\u1ebfn \u0110\xecnh t\u1edbi \u0111\xf3 kho\u1ea3ng "+C.AA(v.gnj())+", xe m\xe1y ch\u1eebng "+C.AB(v.gmn())+"."
s=" From B\u1ebfn \u0110\xecnh port it is about "+C.AA(v.gnj())+", around "+C.AB(v.gmn())+" by motorbike."
if(r.a===D.b)t=s}return u+t},
bP6(d){var w,v,u,t,s,r,q,p=A.a([],x.v)
for(w=$.cq().gbI(),v=w.length,u=d.a,t=d.c,s=0;s<v;++s){r=w[s]
if(r.c==="sight"){q=r.a
q=q!==u&&r.r===d.goA()&&q!=="sight_daobe"&&A.dA(q)!=null}else q=!1
if(q){q=t==null?null:t.d
q.toString
p.push(new A.c(r,D.ed.mS(D.dO,q,r.d)))}}D.c.c0(p,new C.bb_())
if(p.length===0)p=null
else{p=A.dA(D.c.gN(p).a.a)
w=p.b
p=p.CW.a
p=D.c.gN(($.d().a===D.b?p:w).split(" ("))}return p},
bQh(){var w,v,u,t,s,r,q,p,o,n,m,l=A.F(x.N,x.cS)
for(w=$.cq().gbI(),v=w.length,u=0;u<v;++u){t=w[u]
l.p(0,t.a,t.d)}for(s=0,r=D.W,q=1;q<6;++q){p=l.h(0,B.BM[q-1])
o=l.h(0,B.BM[q])
n=p==null||o==null?null:A.a0i(p,o,D.f7)
if(n==null)continue
s+=n.gnj()
r=new A.bc(r.a+n.gmn().a)}l=""+D.e.aA(s/1000)
w=""+D.e.aA(D.h.aM(r.a,6e7)/5)*5
v="M\u1ed9t v\xf2ng t\u1eeb c\u1ea3ng B\u1ebfn \u0110\xecnh qua Ch\xf9a Hang, Hang C\xe2u, Th\u1edbi L\u1edbi, T\xf2 V\xf2 r\u1ed3i v\u1ec1 c\u1ea3ng d\xe0i kho\u1ea3ng "+l+" km. Xe m\xe1y ch\u1ea1y li\u1ec1n ch\u1eebng "+w+" ph\xfat. T\xednh c\u1ea3 l\xfac d\u1eebng ng\u1eafm c\u1ea3nh th\xec n\xean d\xe0nh n\u1eeda ng\xe0y."
w="A loop from B\u1ebfn \u0110\xecnh port past Ch\xf9a Hang, Hang C\xe2u, Th\u1edbi L\u1edbi and T\xf2 V\xf2 and back is about "+l+" km, around "+w+" minutes of riding. With stops, set aside half a day."
l=$.d().a===D.b
w=l?w:v
v=l?"The road up Th\u1edbi L\u1edbi is steep with sharp turns, so ride slowly.":"\u0110\u01b0\u1eddng l\xean Th\u1edbi L\u1edbi d\u1ed1c v\xe0 cua g\u1ea5p, n\xean ch\u1ea1y ch\u1eadm."
m=l?B.anh:B.an2
return new C.bF(w,v,"/map",D.p,B.a1,m,l?"around the island":"\u0111i v\xf2ng \u0111\u1ea3o",null,null)},
ahg(d,a0){var w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e=null
if(d.Y("ch\xe1y|h\u1ecfa ho\u1ea1n|ch\xe1y nh\xe0|b\u1ecb ch\xe1y|ch\u1eefa ch\xe1y|c\u1ee9u h\u1ecfa",!0)!=null||d.W("fire|burning",!0)!=null)w="114"
else if(d.Y("t\xe0u c\xe1|g\u1eb7p n\u1ea1n|tr\xean bi\u1ec3n|m\u1ea5t t\xedch|tr\xf4i|ch\xecm|\u0111\u1eafm|c\u1ee9u n\u1ea1n",!0)!=null||d.W("at sea|missing|sinking|drifting|missing person",!0)!=null)w="112"
else{v=d.Y("c\xf4ng an|tr\u1ed9m|c\u01b0\u1edbp|\u0111\xe1nh nhau|h\xe0nh hung|\u0111e d\u1ecda|b\u1ecb \u0111\xe1nh",!0)!=null||d.W("police|robbed|thief|fight|attacked",!0)!=null?"113":"115"
w=v}u=d.Y("\u0111u\u1ed1i n\u01b0\u1edbc|ch\u1ebft \u0111u\u1ed1i",!0)!=null||d.W("drowning",!0)!=null
t=D.c.ja(D.kT,new C.bd6(w))
if(D.c.b7(a0,new C.bd7(d)))s=e
else if(d.Y("bi\xean ph\xf2ng",!0)!=null||d.W("border guard|coast guard",!0)!=null){v=new A.bb(D.Ie,e,"112")
s=v}else{if(d.Y("c\xf4ng an",!0)!=null||d.W("police",!0)!=null)v=new A.bb(D.If,"util_police","113")
else v=d.Y("b\u1ec7nh vi\u1ec7n|tr\u1ea1m y t\u1ebf|b\xe1c s\u0129",!0)!=null||d.W("hospital|doctor|clinic",!0)!=null?new A.bb(D.Ig,"health_center","115"):e
s=v}v=$.cq().gbI()
r=A.cy(new A.C(v,new C.bd8(s),A.J(v).i("C<1>")))
v=s==null
q=!v
if(q){p=s.a
o=A.aW(p.a)
n=r==null
m=n?"":" "+r.grg()
n=n?e:D.d.n(r.grg(),s.c)
if(n===!0)n=""
else{n=s.c
l="C\u1ea7n g\u1ea5p th\xec g\u1ecdi "+n+"."
n="If it is urgent, call "+n+"."
n="\n\n"+($.d().a===D.b?n:l)}k=o+": "+p.b+"."+m+n}else if(u){p=$.d().a===D.b?"Call 115 and 112 now. Shout for help and throw a float or a rope. Do not jump in unless you are trained.":"G\u1ecdi ngay 115 v\xe0 112. K\xeau ng\u01b0\u1eddi xung quanh gi\xfap, n\xe9m phao ho\u1eb7c d\xe2y, \u0111\u1eebng nh\u1ea3y xu\u1ed1ng n\u1ebfu b\u1ea1n kh\xf4ng bi\u1ebft c\u1ee9u \u0111u\u1ed1i."
k=p}else{p=t.a
o="G\u1ecdi ngay "+w+" ("+p.toLowerCase()+")."
p="Call "+w+" now ("+A.aW(p).toLowerCase()+")."
p=$.d().a===D.b?p:o
k=p}p=$.d()
o=p.a===D.b?"National numbers":"S\u1ed1 to\xe0n qu\u1ed1c"
n=x.bY
m=new A.a0(D.kT,new C.bd9(),n).L(0,"\n")
l=p.a===D.b?"Numbers on the island":"S\u1ed1 tr\xean \u0111\u1ea3o"
n=new A.a0(D.oi,new C.bda(),n).L(0,"\n")
if(q)j=e
else j=p.a===D.b?"Say that you are on L\xfd S\u01a1n island, Qu\u1ea3ng Ng\xe3i province, and name a landmark near you.":"N\xf3i r\xf5 b\u1ea1n \u0111ang \u1edf \u0111\u1ea3o L\xfd S\u01a1n, t\u1ec9nh Qu\u1ea3ng Ng\xe3i, v\xe0 m\u1ed1c d\u1ec5 nh\u1eadn ra g\u1ea7n \u0111\xf3."
if(r!=null)i="/map?point="+r.a
else i=w==="115"&&v?"/map?point=health_center":"/account"
h=A.a([],x.n)
if(q){q=s.a
g=q.a
f="G\u1ecdi "+A.aW(g)
g="Call "+A.aW(g)
g=p.a===D.b?g:f
h.push(new A.fN(g,q.b))}q=v?e:s.c
q="G\u1ecdi "+(q==null?w:q)
g=v?e:s.c
g="Call "+(g==null?w:g)
if(p.a===D.b)q=g
g=v?e:s.c
h.push(new A.fN(q,g==null?w:g))
if(u)h.push(new A.fN(p.a===D.b?"Call 112":"G\u1ecdi 112","112"))
if(v&&w==="115")h.push(C.ti())
if(v&&w==="113")h.push(new A.fN(p.a===D.b?"Call L\xfd S\u01a1n police":"G\u1ecdi C\xf4ng an L\xfd S\u01a1n","0255 3867 231"))
if(v&&w==="112")h.push(C.bcH())
v=p.a===D.b
q=v?B.acr:B.amW
v=v?"emergency numbers":"s\u1ed1 kh\u1ea9n c\u1ea5p"
return new C.bF(k+"\n\n"+o+":\n"+m+"\n\n"+l+":\n"+n,j,i,D.p,h,q,v,e,e)},
beG:function beG(d,e){this.a=d
this.b=e},
bb1:function bb1(d){this.a=d},
baO:function baO(d){this.a=d},
bhS:function bhS(d){this.a=d},
bdu:function bdu(d){this.a=d},
bdv:function bdv(d){this.a=d},
bdC:function bdC(){},
bdw:function bdw(){},
bdx:function bdx(d){this.a=d},
bdy:function bdy(){},
bdz:function bdz(d){this.a=d},
bdA:function bdA(d){this.a=d},
bdB:function bdB(d){this.a=d},
bg7:function bg7(d,e,f){this.a=d
this.b=e
this.c=f},
bg8:function bg8(){},
bg9:function bg9(){},
bga:function bga(){},
bgb:function bgb(){},
bgc:function bgc(){},
bgd:function bgd(){},
bge:function bge(){},
bgf:function bgf(){},
bgh:function bgh(){},
bgi:function bgi(){},
bgg:function bgg(d){this.a=d},
bhJ:function bhJ(d,e){this.a=d
this.b=e},
bhK:function bhK(){},
bdP:function bdP(){},
bg1:function bg1(){},
bg2:function bg2(){},
bg3:function bg3(d){this.a=d},
bg4:function bg4(){},
bg5:function bg5(){},
bg6:function bg6(){},
kw:function kw(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
bdZ:function bdZ(d,e){this.a=d
this.b=e},
bdW:function bdW(){},
bdX:function bdX(d){this.a=d},
bdY:function bdY(){},
bbe:function bbe(){},
ib:function ib(d,e){this.a=d
this.b=e},
bh4:function bh4(d){this.a=d},
bh7:function bh7(d){this.a=d},
bh8:function bh8(d){this.a=d},
bh6:function bh6(){},
bh2:function bh2(){},
bh3:function bh3(){},
bh9:function bh9(d){this.a=d},
bh5:function bh5(){},
bb_:function bb_(){},
bd6:function bd6(d){this.a=d},
bd7:function bd7(d){this.a=d},
bd8:function bd8(d){this.a=d},
bd9:function bd9(){},
bda:function bda(){},
j6(){return new A.fN($.d().a===D.b?"Call Sa K\u1ef3 port":"G\u1ecdi c\u1ea3ng Sa K\u1ef3","02553626431")},
GV(){return new A.fN($.d().a===D.b?"Call B\u1ebfn \u0110\xecnh port":"G\u1ecdi c\u1ea3ng B\u1ebfn \u0110\xecnh","02553879999")},
VJ(){return new A.fN($.d().a===D.b?"Call 115":"G\u1ecdi 115","115")},
ti(){return new A.fN($.d().a===D.b?"Call the medical center":"G\u1ecdi Trung t\xe2m Y t\u1ebf","0255 3867 211")},
bcH(){return new A.fN($.d().a===D.b?"Call the border guard":"G\u1ecdi \u0110\u1ed3n Bi\xean ph\xf2ng","0255 3867 233")},
bTD(d){var w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h=null,g=A.cJ(d,0,h)
if(g.geM()==="https"){if(g.gjb().length!==0){w="\u0110\u1ecdc b\xe0i "+g.gjb()
v="Read article "+g.gjb()
return $.d().a===D.b?v:w}u=g.gje()
$label0$0:{if("vnexpress.net"===u){w=$.d().a===D.b?"Read on VnExpress":"\u0110\u1ecdc tr\xean VnExpress"
break $label0$0}if("baovanhoa.vn"===u){w=$.d().a===D.b?"Read on B\xe1o V\u0103n H\xf3a":"\u0110\u1ecdc tr\xean B\xe1o V\u0103n H\xf3a"
break $label0$0}if("lyson.quangngai.gov.vn"===u){w=$.d().a===D.b?"Official L\xfd S\u01a1n website":"Trang c\u1ee7a \u0111\u1eb7c khu L\xfd S\u01a1n"
break $label0$0}w=$.d().a===D.b?"Read the article":"\u0110\u1ecdc b\xe0i g\u1ed1c"
break $label0$0}return w}t=g.gxM().length>1?g.gxM()[1]:""
s=g.ge0().h(0,"island")==="small"
r=g.gcp()
q="/booking"===r
if(q&&s&&g.ge0().h(0,"seg")==="stay")return $.d().a===D.b?"Stays on \u0110\u1ea3o B\xe9":"N\u01a1i \u1edf tr\xean \u0110\u1ea3o B\xe9"
if(q){p=g.ge0().h(0,"seg")
$label1$1:{if("stay"===p){w=$.d().a===D.b?"See stays":"Xem n\u01a1i \u1edf"
break $label1$1}if("eat"===p){w=$.d().a===D.b?"See places to eat":"Xem qu\xe1n \u0103n"
break $label1$1}if("tour"===p){w=$.d().a===D.b?"See tours":"Xem tour"
break $label1$1}if("bike"===p){w=$.d().a===D.b?"See rentals":"Xem ch\u1ed7 thu\xea xe"
break $label1$1}w=$.d().a===D.b?"See ferry times":"Xem l\u1ecbch t\xe0u"
break $label1$1}return w}o="/map"===r
if(o&&g.ge0().aj("list")){w=s?"B\u1ea3n \u0111\u1ed3 ch\u1ed7 \u1edf \u0110\u1ea3o B\xe9":"Xem tr\xean b\u1ea3n \u0111\u1ed3"
v=s?"\u0110\u1ea3o B\xe9 on the map":"See on the map"
return $.d().a===D.b?v:w}if(o&&g.ge0().h(0,"point")==="sight_cang")return $.d().a===D.b?"Way to B\u1ebfn \u0110\xecnh port":"\u0110\u01b0\u1eddng ra c\u1ea3ng B\u1ebfn \u0110\xecnh"
if(o){w=$.cq().gbI()
if(A.cy(new A.C(w,new C.bgy(g),A.J(w).i("C<1>")))==null)w=$.d().a===D.b?"Open the map":"M\u1edf b\u1ea3n \u0111\u1ed3"
else w=$.d().a===D.b?"Show on the map":"Ch\u1ec9 \u0111\u01b0\u1eddng tr\xean b\u1ea3n \u0111\u1ed3"
return w}if("/home"===r)return $.d().a===D.b?"See on Home":"Xem \u1edf Trang ch\u1ee7"
if("/sights"===r)return $.d().a===D.b?"See all sights":"Xem m\u1ecdi \u0111i\u1ec3m \u0111\u1ebfn"
if("/handbook"===r)return $.d().a===D.b?"Open the guidebook":"M\u1edf C\u1ea9m nang"
if("/specialties"===r)return $.d().a===D.b?"See local products":"Xem \u0111\u1eb7c s\u1ea3n"
if("/itinerary"===r)return $.d().a===D.b?"See itineraries":"Xem l\u1ecbch tr\xecnh"
n="/trip/edit"===r
if(n&&g.ge0().aj("days")){w=g.ge0().h(0,"days")
w.toString
m=A.cw(w,h)
l=m-1
if(l===0)w=$.d().a===D.b?"Plan 1 day":"L\u1eadp l\u1ecbch 1 ng\xe0y"
else{w=""+m
v=""+l
k="L\u1eadp l\u1ecbch "+w+" ng\xe0y "+v+" \u0111\xeam"
j=l===1?"night":"nights"
j="Plan "+w+" days, "+v+" "+j
w=$.d().a===D.b?j:k}return w}if(n)return $.d().a===D.b?"Plan my trip":"X\u1ebfp l\u1ecbch cho t\xf4i"
if("/trip/money"===r)return $.d().a===D.b?"Open shared expenses":"M\u1edf s\u1ed5 chia ti\u1ec1n"
if("/listen"===r)return $.d().a===D.b?"Open the audio list":"M\u1edf danh s\xe1ch b\xe0i nghe"
if("/help"===r)return $.d().a===D.b?"Open Help":"M\u1edf trang Tr\u1ee3 gi\xfap"
if("/credits"===r)return $.d().a===D.b?"See the sources":"Xem ngu\u1ed3n t\u01b0 li\u1ec7u"
if("/privacy"===r)return $.d().a===D.b?"See Privacy":"Xem Quy\u1ec1n ri\xeang t\u01b0"
if("/account"===r)return $.d().a===D.b?"Open the Profile tab":"M\u1edf tab C\xe1 nh\xe2n"
if("/alerts"===r)return $.d().a===D.b?"Open Alerts":"M\u1edf ph\u1ea7n Th\xf4ng b\xe1o"
if("/settings"===r)return $.d().a===D.b?"Open Settings":"M\u1edf C\xe0i \u0111\u1eb7t"
if("/passport"===r)return $.d().a===D.b?"Open the Passport":"M\u1edf H\u1ed9 chi\u1ebfu"
if("/login"===r)return $.d().a===D.b?"Open Sign in":"M\u1edf \u0110\u0103ng nh\u1eadp"
if("/partner"===r)return $.d().a===D.b?"Open the business page":"M\u1edf trang c\u01a1 s\u1edf d\u1ecbch v\u1ee5"
if(D.d.a7(g.gcp(),"/listen/"))return $.d().a===D.b?"Listen":"Nghe b\xe0i n\xe0y"
w=A.fh(t)
i=w==null?h:A.aW(w.b)
if(i==null){w=A.dA(t)
if(w==null)i=h
else{v=w.b
w=w.CW.a
w=D.c.gN(($.d().a===D.b?w:v).split(" ("))
i=w}}if(i!=null&&i.length<=24){w=A.j(i)
v="Xem "+w
w="See "+w
w=$.d().a===D.b?w:v}else w=$.d().a===D.b?"See details":"Xem chi ti\u1ebft"
return w},
bF:function bF(d,e,f,g,h,i,j,k,l){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j
_.w=k
_.x=l},
bgy:function bgy(d){this.a=d},
bPz(d){return D.c.ja($.ai1(),new C.bbm(d))},
bTH(d,e){var w,v,u,t,s,r,q,p,o,n,m,l,k,j=null,i="january february march april may june july august september october november december",h="/handbook"
if(d.Y("t\u1ecfi|h\xe0nh|\xe2m l\u1ecbch|\xe2m|l\u1ec5|l\u1ec5 g\xec|l\u1ec5 h\u1ed9i|h\u1ed9i|khao l\u1ec1|\xe1o kho\xe1c|\xe1o \u1ea5m|l\u1ea1nh|r\xeau|b\xe3o",!0)!=null||d.W("garlic|festival|festivals|harvest|jacket|cold|coat|moss|typhoon|typhoons",!0)!=null)return j
w=d.b
v=A.a7("(?:th\xe1ng|thang) (\\d{1,2})",!0,!1,!1).dd(D.c.L(w," "))
u=v==null
if(!u){t=A.a7("(?:ng\xe0y|ngay) \\d{1,2} (?:th\xe1ng|thang)",!0,!1,!1)
s=D.c.L(w," ")
t=t.b.test(s)}else t=!1
if(t)return j
if(u)r=j
else{u=v.b[1]
u.toString
r=A.cw(u,j)}if(r==null){q=D.c.nc(A.a(i.split(" "),x.s),new C.bgC(d))
if(q>=0)r=q+1
if(d.W("in may",!0)!=null)r=5
if(d.W("in march",!0)!=null)r=3}p=A.a7("(?:30 4|1 5|2 9)(?= |$)",!0,!1,!1).dd(D.c.L(w," "))
w=!1
if(r==null)if(p!=null)w=!(d.Y("t\xe0u|v\xe9|l\u1ecbch t\xe0u|ph\xf2ng",!0)!=null||d.W("ferry|ticket|room",!0)!=null)
if(w)r=p.b[0]==="2 9"?9:4
if(r==null)w=!(d.Y("m\u1ea5y|n\xe0o|g\xec",!0)!=null||d.W("best|which",!0)!=null)
else w=!1
if(w){if(d.Y("m\xf9a n\xe0y|th\xe1ng n\xe0y|d\u1ea1o n\xe0y|th\u1eddi \u0111i\u1ec3m n\xe0y",!0)!=null||d.W("this month|this season|this time of year",!0)!=null)r=A.a1(e)
if(d.Y("m\xf9a h\xe8|h\xe8 n\xe0y|h\xe8|ngh\u1ec9 h\xe8",!0)!=null||d.W("in summer|this summer|summer",!0)!=null)r=6
if(d.Y("m\xf9a \u0111\xf4ng|cu\u1ed1i n\u0103m|m\xf9a bi\u1ec3n \u0111\u1ed9ng|noel|gi\xe1ng sinh|t\u1ebft d\u01b0\u01a1ng",!0)!=null||d.W("in winter|winter|christmas|new year s eve",!0)!=null)r=12
if(d.Y("m\xf9a thu",!0)!=null||d.W("autumn",!0)!=null)r=9
if(r!=null)w=d.Y("t\xe0u|v\xe9|l\u1ecbch t\xe0u",!0)!=null||d.W("ferry|ticket",!0)!=null
else w=!1
if(w)r=j}w=$.d()
u=w.a===D.b
o=u?B.abH:B.aaB
if(r!=null&&r>=1&&r<=12){n=u?new C.bgD().$1(D.c.dh(A.a(i.split(" "),x.s),r-1)):"Th\xe1ng "+A.j(r)
if(r===3){u=n+" b\u1eaft \u0111\u1ea7u m\xf9a kh\xf4, bi\u1ec3n th\u01b0\u1eddng \xeam h\u01a1n. \u0110\xe2y c\u0169ng l\xe0 l\xfac n\xf4ng d\xe2n thu ho\u1ea1ch v\xe0 ph\u01a1i t\u1ecfi."
t=n+" is the start of the dry season, and the sea is usually calmer. Farmers also harvest and dry the garlic around this time."
w=w.a
m=w===D.b?t:u}else{l=C.bPz(r)
$label0$0:{u=l.a
t=l.b
s=l.c
k=n+" n\u1eb1m trong "+u.toLowerCase()+" ("+t.toLowerCase()+"). "+s
s=n+" is in the "+A.aW(u).toLowerCase()+" ("+A.aW(t)+"). "+A.aW(s)
w=w.a
u=w===D.b?s:k
break $label0$0}m=u}w=w===D.b
u=w?"Every year is different, so check the ferry times before you book a room.":"Bi\u1ec3n m\u1ed7i n\u0103m m\u1ed7i kh\xe1c, xem l\u1ecbch t\xe0u tr\u01b0\u1edbc khi \u0111\u1eb7t ph\xf2ng."
t="\u0111i th\xe1ng "+A.j(r)
return new C.bF(m,u,h,D.p,B.a1,o,w?n:t,j,j)}if(d.Y("t\u1ebft|t\u1ebft nguy\xean \u0111\xe1n|d\u1ecbp t\u1ebft|m\xf9ng",!0)!=null||d.W("tet|lunar new year|new year",!0)!=null){w=w.a===D.b
u=w?"At T\u1ebft the island has the boat race on days 4 to 7, a joint race on day 8, and the pomelo game on the afternoon of day 7.\n\nT\u1ebft falls in the rough sea season and ferries may stop for days. Leave spare days for the trip back.":"D\u1ecbp T\u1ebft \u0111\u1ea3o c\xf3 \u0111ua thuy\u1ec1n t\u1ee9 linh t\u1eeb m\xf9ng 4 \u0111\u1ebfn m\xf9ng 7, m\xf9ng 8 hai l\xe0ng \u0111ua chung, v\xe0 h\u1ed9i d\u1ed3i b\xf2ng chi\u1ec1u m\xf9ng 7.\n\nT\u1ebft r\u01a1i v\xe0o m\xf9a bi\u1ec3n \u0111\u1ed9ng, t\xe0u c\xf3 th\u1ec3 d\u1eebng nhi\u1ec1u ng\xe0y. N\xean \u0111\u1ec3 d\u01b0 ng\xe0y v\u1ec1."
t=w?"Ask if your stay and the restaurants are open during T\u1ebft.":"H\u1ecfi tr\u01b0\u1edbc n\u01a1i \u1edf v\xe0 qu\xe1n \u0103n c\xf3 m\u1edf c\u1eeda d\u1ecbp T\u1ebft kh\xf4ng."
return new C.bF(u,t,h,D.p,B.a1,o,w?"Tet":"d\u1ecbp T\u1ebft",j,j)}return j},
bvW(d){return $.d().a===D.b?D.e.ai(d,1):D.d.ff(D.e.ai(d,1),".",",")},
bwz(d){var w=!1
if(d.Y("bi\u1ec3n \u0111\u1ed9ng|bi\u1ec3n c\xf3 \u0111\u1ed9ng|bi\u1ec3n s\u1ebd \u0111\u1ed9ng|bi\u1ec3n c\xf2n \u0111\u1ed9ng|bi\u1ec3n h\u1ebft \u0111\u1ed9ng|bi\u1ec3n \xeam|bi\u1ec3n c\xf3 \xeam|bi\u1ec3n l\u1eb7ng|s\xf3ng to|s\xf3ng c\xf3 to|s\xf3ng l\u1edbn|s\xf3ng c\xf3 l\u1edbn|s\xf3ng cao|d\u1ef1 b\xe1o bi\u1ec3n|d\u1ef1 b\xe1o s\xf3ng",!0)!=null||d.W("sea forecast|wave forecast|waves forecast|rough sea|sea be rough|sea be calm|sea get rough|sea calm|calm sea|big waves|waves be",!0)!=null)if(d.Y("ng\xe0y t\u1edbi|ng\xe0y mai|mai|ng\xe0y kia|m\u1ed1t|h\xf4m n\u1eefa|ng\xe0y n\u1eefa|s\u1eafp t\u1edbi|t\u1edbi \u0111\xe2y|d\u1ef1 b\xe1o|khi n\xe0o|bao gi\u1edd",!0)!=null||d.W("next|tomorrow|coming|forecast|when|days",!0)!=null)w=!(d.Y("t\xe0u|ca n\xf4|v\xe9|th\xe1ng|m\xf9a|l\u1ecbch tr\xecnh|tour|\u0111i \u0111\u01b0\u1ee3c",!0)!=null||d.W("ferry|ferries|boat|month|season|itinerary|tour|ticket",!0)!=null)
return w},
bhV(a1,a2,a3){var w,v,u,t,s,r,q,p,o,n,m,l,k,j,i=null,h=C.GZ(a2,a3),g=h!=null&&h.qw(A.bA(A.ao(a3),A.a1(a3),A.ab(a3),0,0,0,0,0))||a2.Y("cu\u1ed1i tu\u1ea7n|tu\u1ea7n sau|tu\u1ea7n t\u1edbi",!0)!=null||a2.W("weekend|next week",!0)!=null,f=$.d(),e=f.a===D.b,d=e?B.Cu:B.Cn,a0=e?"weather":"th\u1eddi ti\u1ebft"
if(a1==null){f=e?"I could not load the weather. Open Home when you are online, it is at the top of the page.":"M\xecnh ch\u01b0a t\u1ea3i \u0111\u01b0\u1ee3c th\u1eddi ti\u1ebft. B\u1ea1n m\u1edf Trang ch\u1ee7 khi c\xf3 m\u1ea1ng, s\u1ed1 li\u1ec7u n\u1eb1m \u1edf \u0111\u1ea7u trang."
return new C.bF(f,e?"To be sure about ferries, call Sa K\u1ef3 port: 0255 3626 431.":"Mu\u1ed1n ch\u1eafc chuy\u1ec7n t\xe0u th\xec g\u1ecdi c\u1ea3ng Sa K\u1ef3: 0255 3626 431.","/home",D.p,B.a1,d,a0,i,i)}e=e?"Sky":"Tr\u1eddi"
w=a1.gTA()
v=D.e.aA(a1.a)
u=f.a===D.b?"today":"h\xf4m nay"
t=D.e.aA(a1.b)
s=D.e.aA(a1.c)
r="Gi\xf3: c\u1ea5p "+a1.gpV()+", h\u01b0\u1edbng "+a1.gag8()
q="Wind: force "+a1.gpV()+", from "+a1.gag7()
if(f.a===D.b)r=q
q=x.s
r=A.a(["\u2022 "+e+": "+w.toLowerCase()+", "+v+"\xb0C ("+u+" "+t+"\u2013"+s+"\xb0C)","\u2022 "+r],q)
e=a1.w
w=e==null
if(!w||a1.x!=null){v=f.a===D.b?"Waves":"S\xf3ng"
u=A.a([],q)
if(!w)u.push(C.bvW(e)+" m")
e=a1.x
if(e!=null){w=f.a===D.b?"highest today":"cao nh\u1ea5t trong ng\xe0y"
u.push(w+" "+C.bvW(e)+" m")}r.push("\u2022 "+v+": "+D.c.L(u,", "))}if(a2.Y("s\xf3ng|bi\u1ec3n",!0)!=null||a2.W("wave|waves|sea",!0)!=null)p=r.length-1
else p=a2.Y("gi\xf3",!0)!=null||a2.W("wind|windy",!0)!=null?1:0
D.c.iP(r,0,D.c.hw(r,p))
o=C.bwz(a2)
e=$.bV().dn("switches")
n=e.h(0,"forecast")!=="off"?a1.z:i
if(n==null||n.gim().length===0)m=i
else{e=n.gjo()
w=n.gWS()
q=A.a([],q)
for(v=n.gim(),u=v.length,l=0;l<v.length;v.length===u||(0,A.z)(v),++l){k=v[l]
t=k.a
s=A.fQ(t)
t=A.a1(A.fQ(t))
s=""+A.ab(s)
j=s+"/"+t
t=s+" "+D.dD[t-1]
t=f.a===D.b?t:j
s=D.c.gN(k.b)
if(f.a===D.b)s=D.e.ai(s,1)
else{s=D.e.ai(s,1)
s=A.bmH(s,".",",",0)}q.push("\u2022 "+t+": "+s+" m, "+k.gXb().toLowerCase())}v=D.c.L(q,"\n")
u=f.a===D.b?"This is a forecast, it can change.":"\u0110\xe2y l\xe0 d\u1ef1 b\xe1o, c\xf3 th\u1ec3 thay \u0111\u1ed5i."
m=e+". "+w+"\n"+v+"\n"+u}e=D.h.aM(new A.ak(Date.now(),0,!1).cS(a1.y).a,36e8)
if(g&&m==null)w=(f.a===D.b?"I only have the weather for today, not a forecast.":"M\xecnh ch\u1ec9 c\xf3 th\u1eddi ti\u1ebft h\xf4m nay, ch\u01b0a c\xf3 d\u1ef1 b\xe1o cho ng\xe0y sau.")+"\n\n"
else w=""
v=o&&m!=null?m+"\n\n":""
if(e>=3)e=f.a===D.b?"Saved earlier, it may have changed":"S\u1ed1 li\u1ec7u l\u01b0u t\u1eeb tr\u01b0\u1edbc, c\xf3 th\u1ec3 \u0111\xe3 kh\xe1c"
else e=f.a===D.b?"L\xfd S\u01a1n right now":"L\xfd S\u01a1n l\xfac n\xe0y"
r=D.c.L(r,"\n")
u=o||m==null?"":"\n\n"+m
if(a1.gadn())f=f.a===D.b?"The sea is rough. The port decides if ferries run, so check the ferry times before you go to the port.":"Bi\u1ec3n \u0111ang \u0111\u1ed9ng. T\xe0u c\xf3 ch\u1ea1y hay kh\xf4ng do c\u1ea3ng quy\u1ebft \u0111\u1ecbnh, xem l\u1ecbch t\xe0u tr\u01b0\u1edbc khi ra c\u1ea3ng."
else f=f.a===D.b?"The port decides if ferries run, so check the ferry times.":"T\xe0u c\xf3 ch\u1ea1y hay kh\xf4ng do c\u1ea3ng quy\u1ebft \u0111\u1ecbnh, xem l\u1ecbch t\xe0u."
return new C.bF(w+v+e+":\n\n"+r+u,f,"/home",D.p,B.a1,d,a0,i,i)},
bbm:function bbm(d){this.a=d},
bgC:function bgC(d){this.a=d},
bgD:function bgD(){},
bD0(d){return new C.q2(d,null,!0,D.p,B.a1,D.p,null)},
bD1(d,e,f,g){return new C.Bj(A.bRG(),new C.akK(),C.bSr(),g,B.P3,B.u9)},
boy(d,e,f,g){return C.bD1(d,e,f,g)},
biF(d){var w,v,u
for(w=0;w<4;++w){v=B.arH[w]
u=v.a
if(d.Y(v.b,!0)!=null||d.W(v.c,!0)!=null)return u}return null},
bD2(d){var w
$label0$0:{if(B.kU===d){w=$.d().a===D.b?"places to stay":"ch\u1ed7 \u1edf"
break $label0$0}if(B.kV===d){w=$.d().a===D.b?"places to eat":"qu\xe1n \u0103n"
break $label0$0}if(B.ow===d){w=$.d().a===D.b?"motorbike rental":"thu\xea xe m\xe1y"
break $label0$0}if(B.ov===d){w="tour"
break $label0$0}if(B.ou===d){w=$.d().a===D.b?"ferry":"l\u1ecbch t\xe0u"
break $label0$0}w=null
break $label0$0}return w},
wI(d){var w,v=C.boA(d,new C.aky(d))
if($.d().a!==D.b)return v==null?C.boB(d):v
w=C.boB(d)
if(w==null)w=d.gyb()?null:v
return w},
boB(d){return C.boA(d,new C.akz(d))},
boF(){if($.d().a===D.b){var w=$.bvg
if(w==null){w=C.buX()
$.bvg=w}}else{w=$.bwr
if(w==null){w=C.buX()
$.bwr=w}}w=A.W(w,!0,x.l)
D.c.u(w,B.Cd)
D.c.u(w,$.bBQ())
D.c.u(w,$.bBE())
return w},
boA(d,e){var w,v,u,t,s,r,q,p,o
for(w=C.boF(),v=w.length,u=x.N,t=null,s=0,r=0;r<w.length;w.length===v||(0,A.z)(w),++r){q=w[r]
p=e.$1(q)
if(p>0&&q.c===B.ox)return new A.Sr(q,p)
if(p>s){if(q.ay){o=A.W(q.a,!0,u)
D.c.u(o,q.r.c)
o=C.bD_(d,o).length!==0}else o=!1
o=!o}else o=!1
if(o){s=p
t=q}}return t==null?null:new A.Sr(t,s)},
boE(d){var w,v,u=null
if(d.Y("t\u1ea1m tr\xfa|khai b\xe1o l\u01b0u tr\xfa",!0)!=null||d.W("register|registration",!0)!=null)return u
w=C.wI(d)
v=w==null?u:w.a
if((v==null?u:v.c)===B.ox){w=A.W(v.a,!0,x.N)
D.c.u(w,v.r.c)}else w=u
return w},
boC(d){var w,v,u=!1
if(C.w_(d).length>1){w=$.bn_()
v=D.c.L(d.b," ")
if(!w.b.test(v)){u=C.aha(d)
u=(u==null?null:u.a)===B.i9||d.Y("t\u1eeb|c\xe1ch|g\u1ea7n h\u01a1n",!0)!=null||d.W("from|between",!0)!=null}}return u},
boz(d){var w
if(d.b.length>1){w=!0
if(C.w_(d).length===0)if(C.H5(d)==null){w=C.wI(d)
w=(w==null?null:w.a.ay)===!1}}else w=!1
return w},
bD3(d){var w,v,u=null,t=d.b
if(t.length>8||d.Y("thuy\u1ebft minh|gi\u1ecdng|b\xe0i nghe|h\u01b0\u1edbng d\u1eabn vi\xean",!0)!=null||d.W("audio|guide|voice",!0)!=null)return u
w=d.Y("ti\u1ebfng anh",!0)!=null||d.W("english",!0)!=null
if(w===(d.Y("ti\u1ebfng vi\u1ec7t",!0)!=null||d.W("vietnamese|tieng viet",!0)!=null))return u
if(d.Y("ng\u01b0\u1eddi d\xe2n|ng\u01b0\u1eddi \u0111\u1ea3o|d\xe2n \u0111\u1ea3o|\u1edf \u0111\u1ea3o|tr\xean \u0111\u1ea3o|\u1edf \u0111\xf3|h\u1ecd|nh\xe2n vi\xean|ch\u1ee7 nh\xe0",!0)!=null||d.W("they|people|locals|local|staff|anyone|islanders|island|there",!0)!=null)return u
if(!(d.Y("\u0111\u1ed5i|chuy\u1ec3n|n\xf3i|tr\u1ea3 l\u1eddi|d\xf9ng|sang|b\u1eb1ng",!0)!=null||d.W("please|switch|change|speak|answer|in|use|can you|do you",!0)!=null||t.length<=2))return u
t=$.d().a===D.b
v=t?"I will answer in English from now on. To change back to Vietnamese, tap VI at the top.":"T\u1eeb gi\u1edd m\xecnh tr\u1ea3 l\u1eddi b\u1eb1ng ti\u1ebfng Vi\u1ec7t. Mu\u1ed1n \u0111\u1ed5i sang ti\u1ebfng Anh (English), b\u1ea5m n\xfat EN \u1edf g\xf3c tr\xean."
return new C.bF(v,u,u,D.p,B.a1,t?B.aO:B.aU,u,u,w)},
biE(d){var w,v,u,t,s,r=A.a([],x.s)
for(w=d.split("\n"),v=w.length,u=0,t=0;t<v;++t){s=w[t]
if(D.d.a7(s,"\u2022"))++u
else if(!D.d.a7(s," "))u=0
if(u<=3)r.push(s)}w=D.c.L(r,"\n")
v=A.a7("\\n\\n(?:C\xf2n \\d+ n\u01a1i|\\d+ more)[^\\n]*",!0,!1,!1)
return A.bv(w,v,"")},
boG(d){var w,v=null,u=$.d(),t=u.a===D.b?B.arE:B.afq
if(d.Y("ngu|ngu qu\xe1|d\u1edf qu\xe1|d\u1edf \u1eb9c|t\u1ec7 qu\xe1|v\xf4 d\u1ee5ng|tr\u1ea3 l\u1eddi sai|sai r\u1ed3i|kh\xf4ng \u0111\xfang|ch\xe1n qu\xe1",!0)!=null||d.W("stupid|useless|wrong answer|that is wrong|you are wrong",!0)!=null)return new C.bF(u.a===D.b?'Sorry, that was not what you needed. Try a short, clear question, such as "ferry times tomorrow" or "homestay under 400k".':'Xin l\u1ed7i, m\xecnh tr\u1ea3 l\u1eddi ch\u01b0a \u0111\xfang \xfd b\u1ea1n. B\u1ea1n th\u1eed h\u1ecfi ng\u1eafn v\xe0 r\xf5 h\u01a1n, v\xed d\u1ee5 "l\u1ecbch t\xe0u ng\xe0y mai" ho\u1eb7c "homestay d\u01b0\u1edbi 400k".',v,v,D.p,B.a1,t,v,v,v)
if(d.Y("c\u1ea3m \u01a1n|c\xe1m \u01a1n|c\u1ea3m \u01a1n nhi\u1ec1u|tks|thanks|thank",!0)!=null||d.W("thanks|thank you|thank|thx",!0)!=null)return new C.bF(u.a===D.b?"You are welcome! Have a great trip on L\xfd S\u01a1n island.":"Kh\xf4ng c\xf3 g\xec! Ch\xfac b\u1ea1n c\xf3 chuy\u1ebfn \u0111i vui tr\xean \u0111\u1ea3o L\xfd S\u01a1n.",v,v,D.p,B.a1,D.p,v,v,v)
if(d.Y("t\u1ea1m bi\u1ec7t|bye|bai|h\u1eb9n g\u1eb7p l\u1ea1i|ch\xe0o nh\xe9",!0)!=null||d.W("bye|goodbye|see you",!0)!=null)return new C.bF(u.a===D.b?"Goodbye! Have a great trip. Check the ferry times again before you go to the port.":"T\u1ea1m bi\u1ec7t! Ch\xfac b\u1ea1n c\xf3 chuy\u1ebfn \u0111i vui. Tr\u01b0\u1edbc khi ra c\u1ea3ng, nh\u1edb xem l\u1ea1i l\u1ecbch t\xe0u.",v,v,D.p,B.a1,D.p,v,v,v)
if(d.Y("xin ch\xe0o|ch\xe0o|ch\xe0o b\u1ea1n|hello|hi|hey|alo|h\u1ebf l\xf4",!0)!=null||d.W("hello|hi|hey|good morning|good afternoon|good evening",!0)!=null)return new C.bF(u.a===D.b?"Hello! You can ask me about ferry times, stays, food, sights, rentals or how to prepare for your trip.":"Ch\xe0o b\u1ea1n! B\u1ea1n c\xf3 th\u1ec3 h\u1ecfi m\xecnh v\u1ec1 l\u1ecbch t\xe0u, ch\u1ed7 \u1edf, \u0103n u\u1ed1ng, \u0111i\u1ec3m \u0111\u1ebfn, thu\xea xe ho\u1eb7c c\xe1ch chu\u1ea9n b\u1ecb chuy\u1ebfn \u0111i.",v,v,D.p,B.a1,t,v,v,v)
if(d.b.length<=4)w=d.Y("ok|oke|okay|okie|\u1eeb|v\xe2ng|d\u1ea1|\u0111\u01b0\u1ee3c r\u1ed3i|hi\u1ec3u r\u1ed3i|hay qu\xe1|t\u1ed1t qu\xe1|tuy\u1ec7t|gi\u1ecfi|hay|r\u1ed3i",!0)!=null||d.W("ok|okay|great|good|nice|cool|got it|yes",!0)!=null
else w=!1
if(w)return new C.bF(u.a===D.b?"Ask me anything else you need.":"B\u1ea1n c\u1ee9 h\u1ecfi ti\u1ebfp khi c\u1ea7n nh\xe9.",v,v,D.p,B.a1,t,v,v,v)
return v},
bD4(d){var w,v,u,t,s,r,q=$.by().gbI().length*1000+$.cq().gbI().length
if(q!==$.box)$.biD=$.biC=null
$.box=q
w=$.d()
if(w.a===D.b){v=$.biC
if(v==null){v=C.bow(C.bly())
$.biC=v}}else{v=$.biD
if(v==null){v=C.bow(C.bly())
$.biD=v}}u=v.aQD(d)
if(u==null)return null
v=u.a
t=u.b
w=w.a===D.b
s=w?"I found this in the app. If it is not what you meant, try a shorter question.":"M\xecnh t\xecm th\u1ea5y \u0111o\u1ea1n n\xe0y trong app. N\u1ebfu ch\u01b0a \u0111\xfang \xfd, b\u1ea1n h\u1ecfi l\u1ea1i ng\u1eafn h\u01a1n nh\xe9."
r=u.c
w=w?B.Bt:B.BT
return new C.bF(v+":\n\n"+t,s,r,D.p,B.a1,w,v,null,null)},
boD(){var w,v,u,t,s,r,q,p,o,n,m,l="[^a-z0-9]+",k=x.N,j=A.du(["stock","gold","news","vang","chung","khoan"],k)
for(w=C.boF(),v=w.length,u=0;u<w.length;w.length===v||(0,A.z)(w),++u){t=w[u]
if($.d().a===D.b){s=A.W(t.r.c,!0,k)
D.c.u(s,t.x)}else{s=A.W(t.a,!0,k)
D.c.u(s,t.w)}r=s.length
q=0
for(;q<s.length;s.length===r||(0,A.z)(s),++q)for(p=D.d.iY(A.fg(s[q]),A.a7(l,!0,!1,!1)),o=p.length,n=0;n<p.length;p.length===o||(0,A.z)(p),++n){m=p[n]
if(m.length>2)j.H(0,m)}}for(k=$.by().gbI(),w=k.length,u=0;u<w;++u)for(v=D.d.iY(A.fg(k[u].b),A.a7(l,!0,!1,!1)),s=v.length,q=0;q<v.length;v.length===s||(0,A.z)(v),++q){m=v[q]
if(m.length>2)j.H(0,m)}return j},
q2:function q2(d,e,f,g,h,i,j){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j},
Bj:function Bj(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.f=_.e=null
_.r=h
_.w=null
_.x=i},
akK:function akK(){},
akG:function akG(){},
akH:function akH(){},
akJ:function akJ(d,e){this.a=d
this.b=e},
aky:function aky(d){this.a=d},
akz:function akz(d){this.a=d},
akE:function akE(d){this.a=d},
akF:function akF(d){this.a=d},
akB:function akB(d){this.a=d},
akC:function akC(){},
akD:function akD(){},
akI:function akI(){},
akA:function akA(d){this.a=d},
boJ(d,e){var w,v=$.d()
if(v.a!==D.b&&C.bSC(d))w=B.a8h
else w=v.a===D.b&&C.bxi(d)?B.alg:D.p
v=A.W(w,!0,x.N)
D.c.u(v,e.f)
return v.length===0?null:v},
bSC(d){var w
if(C.bxi(d))return!1
w=A.dv(D.d.iY(d.toLowerCase(),A.a7("[^a-z]+",!0,!1,!1)),x.N).jQ(B.aSR)
return w.gF(w)>=2},
bxi(d){var w=A.a7("[\xe0-\u1ef9\u0111]",!0,!1,!1),v=A.a7("l\xfd s\u01a1n|\u0111\u1ea3o b\xe9|sa k\u1ef3|ch\xf9a hang|hang c\xe2u|t\xf2 v\xf2|th\u1edbi l\u1edbi|b\u1ebfn \u0111\xecnh",!0,!1,!1)
v=A.bv(d.toLowerCase(),v,"")
return w.b.test(v)},
Ia:function Ia(d,e,f){var _=this
_.a=d
_.c=_.b=$
_.d=e
_.e=!1
_.f=null
_.r=!1
_.y2$=_.w=0
_.P$=f
_.R$=_.al$=0},
akM:function akM(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
bh0:function bh0(d){this.a=d},
bmF(d,e,f){var w,v,u,t,s,r,q,p,o,n,m=null,l=252e8,k=A.fg(C.byw(d)),j=new C.bha(k),i=C.ahu(d),h=A.a7(" (mot|hai|ba|bon|nam|one|two|three|four|five) (?:ngay|days?) ",!0,!1,!1).dd(k)
h=B.auo.h(0,h==null?m:h.b[1])
if(h==null){h=A.a7(" (\\d) ngay ",!0,!1,!1).dd(k)
h=h==null?m:h.b[1]}if(h==null){h=A.a7(" (\\d)n\\dd ",!0,!1,!1).dd(k)
h=h==null?m:h.b[1]
w=h}else w=h
if(w==null){h=A.a7(" (\\d) days? ",!0,!1,!1).dd(k)
w=h==null?m:h.b[1]}h=x.s
v=j.$1(A.a(["tre nho","tre em","em be","con nho","kids","kid","child","children","baby","toddler"],h))
u=j.$1(A.a(["bao nhieu tien","het bao nhieu","ton bao nhieu","ton co nao","ton khoang","ton nhieu","ton kem","ton tien","het khoang","het co","het nhieu","mat bao nhieu","bao nhieu la du","du khong","tam bao nhieu","chi phi","ngan sach","can bao nhieu","budget","how much money","cost","how much for","how much is it for"],h))
t=A.a7(" (?:xep|sap xep|lap|len|soan|lam|tao|goi y) (?:\\S+ ){0,4}(?:lich|lich trinh|ke hoach) (?!tau )",!0,!1,!1)
s=!0
if(!t.b.test(k))if(!j.$1(A.a(["lap lich","len lich","len ke hoach","lap ke hoach","xep lich","plan","make a plan"],h)))if(w!=null)if(i==null)t=u&&!j.$1(A.a(["xe","xe may","phong","thue","motorbike","room","rent","hotel"],h))
else t=s
else t=!1
else t=s
else t=s
if(t){r=f.bu(new C.mF(w==null?m:D.h.cd(A.cw(w,m),1,5),m,i,!1,v,m,m,m))
q=r.a
p=new C.mF(m,r.b,m,!1,r.e,m,r.r,m).gJn()
o=p.length===0?"":" ("+D.c.L(p,", ")+")"
j=q==null
h=j?"":" "+A.j(q)+" ng\xe0y"
t=i==null
if(t)s=u?", r\u1ed3i \u01b0\u1edbc t\xednh chi ph\xed":""
else s=", r\u1ed3i so chi ph\xed v\u1edbi ng\xe2n s\xe1ch "+A.aY(i)
s="M\xecnh x\u1ebfp \u0111\u01b0\u1ee3c l\u1ecbch"+h+" theo gi\u1edd t\xe0u v\xe0 s\u1edf th\xedch c\u1ee7a b\u1ea1n"+o+s+".\n\nB\u1ea5m n\xfat b\xean d\u01b0\u1edbi \u0111\u1ec3 ch\u1ecdn ng\xe0y \u0111i v\xe0 s\u1ed1 ng\u01b0\u1eddi."
if(j)j="your trip"
else{j=q===1?"day":"days"
j=A.j(q)+" "+j}if(t)h=u?", then estimate the cost":""
else h=", then compare the cost with your "+A.aY(i)+" budget"
h="I can plan "+j+" around the ferry times and your interests"+o+h+".\n\nTap the button below to choose the dates and number of people."
j=$.d()
h=j.a===D.b?h:s
t=r.gxP()
return new C.bF(h,m,t,D.p,B.a1,j.a===D.b?B.aO:B.aU,m,m,m)}if(i!=null&&j.$1(A.a(["homestay","khach san","nha nghi","phong","cho o","luu tru","homestays","hotel","hotels","room","rooms","stay","accommodation"],h)))return C.bPJ(i,C.dU(d),f)
t=!j.$1(A.a(["homestay","khach san","nha nghi","phong","cho o","cho ngu","thue xe","tour","hotel","hotels","room","rooms","rental"],h))
if(t&&j.$1(A.a(["gan day","quanh day","gan toi","gan nhat","gan","dang o","near","nearby","nearest","closest","close to"],h))){n=C.bP4(k,j.$1(A.a(["an","quan","quan an","nha hang","ca phe","eat","food","restaurant","restaurants","cafe","coffee","lunch","dinner"],h)))
if(n!=null)return n}if(t&&!j.$1(A.a(["cau ca"],h))&&j.$1(A.a(["hoang hon","mat troi lan","sunset"],h))){j=A.ahE(e.bF().bC(l)).b
h="H\xf4m nay m\u1eb7t tr\u1eddi l\u1eb7n kho\u1ea3ng "+A.eZ(j)+". Nhi\u1ec1u ng\u01b0\u1eddi ng\u1eafm ho\xe0ng h\xf4n \u1edf C\u1ed5ng T\xf2 V\xf2.\n\nN\xean \u0111\u1ebfn tr\u01b0\u1edbc 30\u201345 ph\xfat. \u0110\xe1 \u1edf \u0111\xe2y tr\u01a1n v\xe0 s\u1eafc, ch\xfa \xfd s\xf3ng khi \u0111\u1ee9ng s\xe1t m\xe9p."
j="Today the sun sets at about "+A.eZ(j)+". Many people watch it at T\xf2 V\xf2 Gate.\n\nGet there 30\u201345 minutes early. The rocks are slippery and sharp, so watch the waves near the edge."
t=$.d().a===D.b
j=t?j:h
return new C.bF(j,m,"/sight/sight_tovo",D.p,B.a1,t?B.ala:B.afT,m,m,m)}if(j.$1(A.a(["binh minh","mat troi moc","sunrise"],h))){j=A.ahE(e.bF().bC(l)).a
h="H\xf4m nay m\u1eb7t tr\u1eddi m\u1ecdc kho\u1ea3ng "+A.eZ(j)+". H\xf2n M\xf9 Cu, ph\xeda \u0111\xf4ng \u0110\u1ea3o L\u1edbn, l\xe0 n\u01a1i \u0111\xf3n b\xecnh minh quen thu\u1ed9c.\n\nN\xean \u0111\u1ebfn tr\u01b0\u1edbc 30 ph\xfat v\xe0 mang \u0111\xe8n pin, v\xec tr\u1eddi c\xf2n t\u1ed1i."
j="Today the sun rises at about "+A.eZ(j)+". H\xf2n M\xf9 Cu, east of the main island, is a favourite place to watch it.\n\nGet there 30 minutes early and bring a torch, because it is still dark."
t=$.d().a===D.b
j=t?j:h
return new C.bF(j,m,"/sight/sight_mucu",D.p,B.a1,t?B.akD:B.ab3,m,m,m)}if(v&&!j.$1(A.a(["ve","ve tau","tau","tuoi","ticket","tickets","ferry","fare","boat","life jacket","ao phao"],h))){j=$.d().a===D.b
h=j?"With small children, you can choose:\n\n\u2022 An electric cart with a driver to go around the island\n\u2022 The garlic fields, seen from the path\n\u2022 The Ho\xe0ng Sa Fleet museum (ask about opening hours first)\n\nAt T\xf2 V\xf2 Gate and Hang C\xe2u the rocks are slippery and close to the waves, so keep children next to you. The road up Th\u1edbi L\u1edbi is steep.":"\u0110i c\xf9ng tr\u1ebb nh\u1ecf, b\u1ea1n c\xf3 th\u1ec3 ch\u1ecdn:\n\n\u2022 Xe \u0111i\u1ec7n c\xf3 t\xe0i x\u1ebf \u0111\u1ec3 \u0111i v\xf2ng \u0111\u1ea3o\n\u2022 Ng\u1eafm ru\u1ed9ng t\u1ecfi t\u1eeb l\u1ed1i \u0111i\n\u2022 Nh\xe0 tr\u01b0ng b\xe0y H\u1ea3i \u0111\u1ed9i Ho\xe0ng Sa (h\u1ecfi gi\u1edd m\u1edf c\u1eeda tr\u01b0\u1edbc)\n\n\u1ede C\u1ed5ng T\xf2 V\xf2 v\xe0 Hang C\xe2u, \u0111\xe1 tr\u01a1n v\xe0 s\xe1t s\xf3ng, n\xean gi\u1eef tr\u1ebb b\xean c\u1ea1nh. \u0110\u01b0\u1eddng l\xean Th\u1edbi L\u1edbi d\u1ed1c."
return new C.bF(h,m,"/trip/edit?interest=family",D.p,B.a1,j?B.aqR:B.af6,m,m,m)}return m},
bPJ(d,e,f){var w,v,u,t,s,r,q,p,o=null,n=C.ahp(e)
if(n==null)n=f.r
w=C.ahj("stay",e,n,o).a
v=w[0]
u=A.J(v).i("C<1>")
t=A.W(new A.C(v,new C.bbx(d),u),!0,u.i("E.E"))
D.c.c0(t,A.by3())
u=w[0]
s=new A.C(u,new C.bby(),A.J(u).i("C<1>")).gF(0)
if(n==null)r=""
else{v=n?" tr\xean \u0110\u1ea3o B\xe9":" tr\xean \u0110\u1ea3o L\u1edbn"
u=n?" on \u0110\u1ea3o B\xe9":" on the main island"
r=$.d().a===D.b?u:v}if(t.length===0){v="Trong app ch\u01b0a c\xf3 n\u01a1i \u1edf n\xe0o"+r+" ghi gi\xe1 t\u1eeb "+A.aY(d)+" tr\u1edf xu\u1ed1ng."
u="No stay in the app"+r+" lists a price of "+A.aY(d)+" or less."
q=$.d()
if(q.a===D.b)v=u
u=q}else{v="N\u01a1i \u1edf"+r+" c\xf3 gi\xe1 t\u1eeb "+A.aY(d)+" tr\u1edf xu\u1ed1ng"
u="Stays"+r+" for "+A.aY(d)+" or less"
q=$.d()
if(q.a===D.b)v=u
v=v+":\n\n"+new A.a0(t,new C.bbz(),A.J(t).i("a0<1,h>")).L(0,"\n")
u=q}v=A.a([v],x.s)
q=w[2]
if(q.length!==0&&t.length!==0){q="App ch\u01b0a ghi n\u01a1i n\xe0o "+D.c.L(q,", ")+"."
w="The app has no stay listed "+D.c.L(w[2],", ")+"."
v.push(u.a===D.b?w:q)}if(s>0){w=""+s
q="C\xf2n "+w+" n\u01a1i \u1edf ch\u01b0a c\xf3 gi\xe1 trong app, b\u1ea1n g\u1ecdi h\u1ecfi th\xeam."
p=s===1?"stay has":"stays have"
p=w+" more "+p+" no price in the app yet, please ask them."
v.push(u.a===D.b?p:q)}if(t.length!==0)v.push(u.a===D.b?y.V:"Gi\xe1 \u0111\u1ec3 tham kh\u1ea3o, n\xean g\u1ecdi h\u1ecfi l\u1ea1i tr\u01b0\u1edbc.")
w=D.c.L(v,"\n\n")
return new C.bF(w,o,"/booking?seg=stay",D.p,B.a1,u.a===D.b?B.aaI:B.acP,o,o,o)},
bvQ(d){return new A.ft(C.bP2(d),x.aQ)},
bP2(d){return function(){var w=d
var v=0,u=2,t,s,r,q
return function $async$bvQ(e,f,g){if(f===1){t=g
v=u}while(true)switch(v){case 0:v=3
return e.b=D.d.ff(D.d.ff(A.fg(w.b),"dinh ",""),"cang ",""),1
case 3:s=A.dA(w.a)
s=s==null?null:s.ch
if(s==null)s=D.p
r=s.length
q=0
case 4:if(!(q<r)){v=6
break}v=7
return e.b=A.fg(s[q]),1
case 7:case 5:++q
v=4
break
case 6:if($.d().a!==D.b){v=1
break}v=8
return e.b=J.bC7(D.c.gN(A.fg(w.gdm()).split(" (")),A.a7(" (peak|gate|port|cave)$",!0,!1,!1),""),1
case 8:case 1:return 0
case 2:return e.c=t,3}}}},
bP4(d,e){var w,v,u,t,s,r,q,p,o,n,m=null,l=" (t\xednh \u0111\u01b0\u1eddng chim bay)",k=" (straight-line distance)",j="/booking?seg=eat",i=A.a7(" gan nhat | nearest | closest ",!0,!1,!1),h=i.b.test(d)
i=$.cq()
w=i.gbI()
v=A.J(w).i("C<1>")
u=A.cy(new A.C(new A.C(w,new C.baS(h),v),new C.baT(d),v.i("C<E.E>")))
if(u==null)t=D.C6
else{w=A.a([],x.v)
for(i=i.gbI(),v=i.length,s=u.r,r=u.d,q=0;q<v;++q){p=i[q]
if(p.c==="eat"&&p.r===s)w.push(new A.c(p,D.ed.mS(D.dO,r,p.d)))}D.c.c0(w,new C.baU())
t=w}i=$.by().gbI()
w=A.J(i).i("C<1>")
o=A.W(new A.C(i,new C.baV(),w),!0,w.i("E.E"))
if(t.length!==0){i="Qu\xe1n \u0103n g\u1ea7n "+u.b+l
w="Places to eat near "+u.gdm()+k
v=$.d()
if(v.a===D.b)i=w
w=A.ca(t,0,A.cP(4,"count",x.S),A.J(t).c)
n=i+":\n\n"+new A.a0(w,new C.baW(),w.$ti.i("a0<az.E,h>")).L(0,"\n")
i=v}else{i=$.d()
w=i.a===D.b
v=w?"The places to eat do not have an exact position on the map yet, so I cannot work out the distance.":"Qu\xe1n \u0103n ch\u01b0a c\xf3 v\u1ecb tr\xed ch\xednh x\xe1c tr\xean b\u1ea3n \u0111\u1ed3, n\xean m\xecnh ch\u01b0a t\xednh \u0111\u01b0\u1ee3c kho\u1ea3ng c\xe1ch."
if(o.length===0)w=""
else{w=w?"Places with a phone number":"C\xe1c qu\xe1n c\xf3 s\u1ed1 li\xean h\u1ec7"
w=w+":\n\n"+new A.a0(o,new C.baX(),A.J(o).i("a0<1,h>")).L(0,"\n")}n=v+" "+w}if(u==null){w=A.a7(" day | toi | here | me | nearby ",!0,!1,!1)
if(!w.b.test(d)&&!e)return m
if(e)w=D.d.ak(n)
else w=i.a===D.b?'Open the Map, tap the list of places and choose "Sort by distance". The app will ask to use your location and only works it out on your phone.':'B\u1ea1n m\u1edf B\u1ea3n \u0111\u1ed3, b\u1ea5m danh s\xe1ch \u0111\u1ecba \u0111i\u1ec3m r\u1ed3i ch\u1ecdn "X\u1ebfp theo kho\u1ea3ng c\xe1ch". App s\u1ebd h\u1ecfi quy\u1ec1n d\xf9ng v\u1ecb tr\xed v\xe0 ch\u1ec9 t\xednh ngay tr\xean m\xe1y b\u1ea1n.'
v=e?j:"/map"
return new C.bF(w,m,v,D.p,B.a1,i.a===D.b?B.Bh:B.Bq,m,m,m)}i=A.a([],x.v)
for(w=$.cq().gbI(),v=w.length,s=u.a,r=u.d,q=0;q<v;++q){p=w[q]
if(p.a!==s&&!p.r&&p.c==="sight")i.push(new A.c(p,D.ed.mS(D.dO,r,p.d)))}D.c.c0(i,new C.baY())
if(e)i=D.d.ak(n)
else{w="G\u1ea7n "+u.b+l
v="Near "+u.gdm()+k
if($.d().a===D.b)w=v
i=A.ca(i,0,A.cP(3,"count",x.S),x.ac)
i=w+":\n\n"+new A.a0(i,new C.baZ(),i.$ti.i("a0<az.E,h>")).L(0,"\n")}if(e)w=j
else w=A.dA(s)==null?"/map":"/sight/"+s
return new C.bF(i,m,w,D.p,B.a1,$.d().a===D.b?B.Bt:B.BT,m,m,m)},
bha:function bha(d){this.a=d},
bhb:function bhb(d){this.a=d},
bbx:function bbx(d){this.a=d},
bby:function bby(){},
bbz:function bbz(){},
baS:function baS(d){this.a=d},
baT:function baT(d){this.a=d},
baR:function baR(d){this.a=d},
baU:function baU(){},
baV:function baV(){},
baW:function baW(){},
baX:function baX(){},
baY:function baY(){},
baZ:function baZ(){},
aKa(d){var w=A.h4(d,null)
if(w==null){w=B.oP.h(0,d)
w.toString}return w},
bkS(d,e){var w,v,u,t,s,r,q,p,o,n,m,l=null,k=" "+A.fg(D.c.L(d.b," "))+" ",j=new C.aK9(k),i=$.bzY().dd(k),h=i==null,g=h?j.$1($.bzW()):l,f=h?j.$1($.bzU()):l
if(!h){w=i.b[1]
w.toString
v=A.cw(w,l)}else if(f!=null){w=f.b[1]
w.toString
w=C.aKa(w)
v=w}else{if(g!=null){w=g.b[1]
w.toString
w=C.aKa(w)+1}else w=l
v=w}if(v!=null)w=v<1||v>30
else w=!1
if(w)v=l
for(w=[$.bzX(),$.bzV()],u=0,t=0;t<2;++t){s=w[t]
if(u>0)break
r=s.dd(k)
if(r==null)q=0
else{p=r.b[1]
p.toString
o=A.h4(p,l)
if(o==null){p=B.oP.h(0,p)
p.toString
q=p}else q=o}if(q<=1)if(q===1){p=A.a7(" (?:di|cho|for) (?:1|mot|one) (?:nguoi|person) ",!0,!1,!1)
p=p.b.test(k)}else p=!1
else p=!0
if(p)u=q}if(u===0){w=A.a7(" (?:vo chong|cap doi|hai dua|2 dua|couple|my wife|my husband|my girlfriend|my boyfriend) ",!0,!1,!1)
w=w.b.test(k)}else w=!1
if(w)u=2
if(u===0){w=A.a7(" (?:mot minh|di minh ho|alone|solo|by myself) ",!0,!1,!1)
w=w.b.test(k)}else w=!1
if(w)u=1
n=$.bzT().dd(k)
w=n==null
if(!w){if(u<=0){p=n.b[1]
p.toString
p=C.aKa(p)>0}else p=!0
p=p&&!D.d.n(k," tuoi ")}else p=!1
if(p){p=n.b[1]
p.toString
u+=C.aKa(p)}p=u<1||u>60?l:u
o=C.bKx(d)
m=!0
if(g==null)if(h){h=A.a7(" (?:ngu lai|qua dem|o lai|nghi lai|nghi dem|overnight|sleep|spend the night|stay the night) ",!0,!1,!1)
h=h.b.test(k)}else h=m
else h=m
if(w){w=A.a7(" (?:tre nho|tre em|em be|con nho|kids?|children|child|baby|toddler) ",!0,!1,!1)
w=w.b.test(k)}else w=!0
return new C.mF(v,p,o,h,w,C.GZ(d,e),l,l)},
bKx(d){var w=C.ahu(d.a)
if(w==null||d.Y("m\u1ed9t ng\u01b0\u1eddi|m\u1ed7i ng\u01b0\u1eddi|m\u1ed9t \u0111\xeam|m\u1ed7i \u0111\xeam|m\u1ed9t ng\xe0y|m\u1ed7i ng\xe0y",!0)!=null||d.W("per person|per night|a night|a day|per day|each",!0)!=null)return null
if(d.Y("ng\xe2n s\xe1ch|kinh ph\xed|budget",!0)!=null||d.W("budget",!0)!=null)return w
if(w<1e6||d.Y("ph\xf2ng|homestay|kh\xe1ch s\u1ea1n|nh\xe0 ngh\u1ec9",!0)!=null||d.W("room|hotel|homestay",!0)!=null)return null
return w},
bwy(d){var w,v
if(d.Y(y.E,!0)!=null||d.W(y.I,!0)!=null){w=$.Ws()
v=A.fg(D.c.L(d.b," "))
if(w.b.test(" "+v+" "))w=!(d.Y("gi\xe1|gi\xe1 v\xe9|bao nhi\xeau ti\u1ec1n",!0)!=null||d.W("price|cost|fare",!0)!=null)
else w=!1
w=!w}else w=!1
return w},
ahq(d){var w=d.Y("\u0111\u1ea3o b\xe9|\u0111\u1ea3o nh\u1ecf|an b\xecnh",!0)!=null||d.W("dao be|small island|an binh",!0)!=null
return new A.abK(d.Y("\u0111\u1ea3o l\u1edbn",!0)!=null||d.W("dao lon|main island|big island",!0)!=null,w)},
bPj(d){var w,v,u,t,s=A.a([],x.t)
for(w=D.d.iY(d.a,$.bB2()),v=w.length,u=0;u<w.length;w.length===v||(0,A.z)(w),++u){t=w[u]
if(D.d.ak(t).length!==0)D.c.u(s,C.bv7(C.dU(t)))}return s},
bv7(a1){var w,v,u,t,s,r,q,p,o,n,m,l,k,j,i=null,h=" ",g=y.E,f=y.I,e="gi\xe1|gi\xe1 v\xe9|bao nhi\xeau ti\u1ec1n",d="price|cost|fare",a0=a1.b
if(a0.length<5){w=A.a([],x.t)
if(a0.length!==0)w.push(a1)
return w}v=" "+D.c.L(a1.c,h)+" "
for(w=$.bAZ().jG(0,v),w=new A.kW(w.a,w.b,w.c),u=A.J(a0),t=u.c,u=u.i("eF<1>"),s=x.e;w.q();){r=w.d
q=(r==null?s.a(r):r).b
p=D.d.ak(D.d.S(v,0,q.index+q[0].length)).split(h).length
if(p>=a0.length)break
q=new A.eF(a0,0,p,u)
q.ka(a0,0,p,t)
o=C.dU(q.L(0,h))
q=new A.eF(a0,p,i,u)
q.ka(a0,p,i,t)
n=C.dU(q.L(0,h))
m=C.ah9(o,i)
l=C.ah9(n,i)
if(m==null||n.b.length<2)continue
q=l==null
if(!(!q&&l!==m)){k=!1
if(q){if(n.Y(g,!0)!=null||n.W(f,!0)!=null){q=$.Ws()
j=A.fg(D.c.L(n.b,h))
if(q.b.test(" "+j+" "))q=!(n.Y(e,!0)!=null||n.W(d,!0)!=null)
else q=!1
q=!q}else q=!1
if(q){if(o.Y(g,!0)!=null||o.W(f,!0)!=null){q=$.Ws()
k=A.fg(D.c.L(o.b,h))
if(q.b.test(" "+k+" "))q=!(o.Y(e,!0)!=null||o.W(d,!0)!=null)
else q=!1
q=!q}else q=!1
q=!q}else q=k}else q=k}else q=!0
if(q){a0=A.a([o],x.t)
D.c.u(a0,C.bv7(n))
return a0}}return A.a([a1],x.t)},
ah9(d,e){var w,v,u,t,s,r,q,p,o,n
if(d.Y(y.u,!0)!=null||d.W(y.A,!0)!=null)return null
w=d.Y("kh\xf4ng \u0111i tour|kh\xf4ng tour|kh\xf4ng mua tour|kh\xf4ng c\u1ea7n tour|kh\xf4ng theo tour|kh\u1ecfi tour",!0)!=null||d.W("no tour|without a tour|not a tour",!0)!=null
v=C.bMJ(d,C.ahq(d).b,e)
u=A.a([],x.ct)
for(t=0;t<7;++t){s=B.ak_[t]
r=s.a
if(!(r===B.j2&&w)){q=d.Y(s.b,!0)
if(q==null)q=d.W(s.c,!0)
if(q!=null)u.push(new A.c(q.a,r))}}if(!v){p=C.bNT(d)
if(p!=null)u.push(new A.c(p.a,B.cu))}D.c.c0(u,new C.bbG())
if(D.c.b7(u,new C.bbH()))return D.c.gN(u).b
if(v)return B.bV
s=!1
if(u.length===0){o=A.a7(" (?:\\d+|mot|hai|ba|bon|one|two|three) (?:dem|nights?) ",!0,!1,!1)
n=A.fg(D.c.L(d.b," "))
if(o.b.test(" "+n+" "))s=d.Y("\u1edf",!0)!=null||d.W("on|in|at",!0)!=null}if(s)return B.fu
u=A.cy(u)
return u==null?null:u.b},
bNT(d){var w
if(d.Y("b\u1ebfn t\xe0u|c\u1ea3ng t\xe0u|c\u1ea7u t\xe0u|t\xe0u c\xe1",!0)!=null||d.W("fishing boat",!0)!=null)return null
w=d.Y("t\xe0u|t\xe0u cao t\u1ed1c|cao t\u1ed1c|v\xe9 t\xe0u|l\u1ecbch t\xe0u",!0)
if(w==null)w=d.W("ferry|ferries|ferry ticket|boat|boats|speedboat",!0)
if(w==null)if(d.Y("b\u1eb1ng g\xec|c\xe1ch n\xe0o|ki\u1ec3u g\xec|\u0111i ki\u1ec3u g\xec|\u0111i th\u1ebf n\xe0o|\u0111i nh\u01b0 th\u1ebf n\xe0o|\u0111i sao|l\xe0m sao|\u0111\u01b0\u1eddng \u0111i|ph\u01b0\u01a1ng ti\u1ec7n|ph\u01b0\u01a1ng ti\u1ec7n g\xec|di chuy\u1ec3n|t\u1eeb \u0111\xe2u|b\u1ebfn n\xe0o|c\u1ea3ng n\xe0o|\u0111i t\u1eeb|gi\xe1|gi\xe1 v\xe9|bao nhi\xeau ti\u1ec1n|nhi\xeau ti\u1ec1n|m\u1ea5y ti\u1ec1n|bao nhi\xeau|chi ph\xed|ti\u1ec1n v\xe9|t\u1ed1n|h\u1ebft bao nhi\xeau|gi\xe1 c\u1ea3|nhi\xeau|bao l\xe2u|m\u1ea5y gi\u1edd",!0)!=null||d.W("how do i get|how to get|how can i get|get to|get there|how do we get|leave from|where from|from where|which pier|how much|price|prices|cost|costs|fare|fares|rate|rates|how long|what time",!0)!=null){w=d.Y("t\u1eeb sa k\u1ef3|sa k\u1ef3 ra|t\u1eeb \u0111\u1ea5t li\u1ec1n|t\u1eeb qu\u1ea3ng ng\xe3i",!0)
if(w==null)w=d.W("from sa ky|from the mainland|from quang ngai",!0)}else w=null
return w},
bMJ(d,e,f){var w,v
if(d.Y("thu\xea ca n\xf4|bao ca n\xf4|t\xe0u c\xe1|thuy\u1ec1n th\xfang|ghe|v\u01b0\u1ee3t bi\u1ec3n|\u0111\u1ea5t li\u1ec1n",!0)!=null||d.W("fishing boat|basket boat|mainland",!0)!=null)return!1
if(d.Y("ca n\xf4|cano",!1)!=null)return!0
w=d.Y("sa k\u1ef3|cao t\u1ed1c|qu\u1ea3ng ng\xe3i|\u0111\u1ea5t li\u1ec1n",!0)!=null||d.W("sa ky|mainland|quang ngai",!0)!=null
if(d.W("boat|boats|speedboat|speedboats",!0)!=null){v=!1
if(!w)if(d.W("fishing|tour",!0)==null)v=e||f===!0
return v}if(!e)return!1
if((d.Y("t\xe0u|thuy\u1ec1n|v\xe9",!0)!=null||d.W("ticket",!0)!=null)&&!w)return!0
if(d.Y("c\xf3 g\xec|ch\u01a1i g\xec|\u1edf \u0111\xe2u|\u0111\u1eb9p|qu\xe1n|\u0103n",!0)!=null||d.W("what to|where is",!0)!=null)return!1
if(d.Y("b\u1eb1ng g\xec|c\xe1ch n\xe0o|ki\u1ec3u g\xec|\u0111i ki\u1ec3u g\xec|\u0111i th\u1ebf n\xe0o|\u0111i nh\u01b0 th\u1ebf n\xe0o|\u0111i sao|l\xe0m sao|\u0111\u01b0\u1eddng \u0111i|ph\u01b0\u01a1ng ti\u1ec7n|ph\u01b0\u01a1ng ti\u1ec7n g\xec|di chuy\u1ec3n|t\u1eeb \u0111\xe2u|b\u1ebfn n\xe0o|c\u1ea3ng n\xe0o|\u0111i t\u1eeb",!0)!=null||d.W("how do i get|how to get|how can i get|get to|get there|how do we get|leave from|where from|from where|which pier",!0)!=null)return!0
v=!1
if(d.Y("\u0111i|ra|qua|sang|t\u1edbi",!0)!=null||d.W("to",!0)!=null)if(C.bwy(d))v=!(d.Y("ph\xf2ng|homestay|tour|qu\xe1n",!0)!=null||d.W("room|hotel|tour",!0)!=null)
return v},
bTW(b4,b5){var w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1={},b2=C.ahq(b4),b3=b2.b
if(b3===b2.a)b3=b3?null:b5
w=A.a([],x.O)
v=A.a([],x.d9)
b1.a=!1
u=new C.bhd(b1,w)
t=C.bPj(b4)
for(s=t.length,r=b3===!0,q=!r,p=b4.a,o=x.Y,n=x.m,m=0;m<t.length;t.length===s||(0,A.z)(t),++m){l=t[m]
k=l.Y("\u0111\u1ea3o b\xe9|\u0111\u1ea3o nh\u1ecf|an b\xecnh",!0)!=null||l.W("dao be|small island|an binh",!0)!=null
j=l.Y("\u0111\u1ea3o l\u1edbn",!0)!=null||l.W("dao lon|main island|big island",!0)!=null
i=k===j?b3:k
if(l.Y(y.E,!0)!=null||l.W(y.I,!0)!=null){h=$.Ws()
g=A.fg(D.c.L(l.b," "))
if(h.b.test(" "+g+" "))h=!(l.Y("gi\xe1|gi\xe1 v\xe9|bao nhi\xeau ti\u1ec1n",!0)!=null||l.W("price|cost|fare",!0)!=null)
else h=!1
f=!h}else f=!1
e=f||l.Y(y.Z,!0)!=null||l.W(y.N,!0)!=null
h=!1
if(l.Y("bao l\xe2u|m\u1ea5y ti\u1ebfng|m\u1ea5y ph\xfat|bao nhi\xeau ph\xfat|bao nhi\xeau ti\u1ebfng",!0)!=null||l.W("how long|how many minutes|how many hours",!0)!=null)if(l.b.length<=6)if(C.ah9(l,null)==null)h=!(l.Y("ch\xf9a|hang|n\xfai|\u0111\u1ec9nh|c\u1ed5ng|h\u1ea3i \u0111\u0103ng|b\xe3i|\u0111\xecnh",!0)!=null||l.W("temple|cave|mountain|gate|lighthouse|beach",!0)!=null)&&D.c.b7(w,new C.bhf())
if(h){for(j=A.cU(w,0,o),h=J.ai(j.a),j=j.b,g=new A.cC(h,j);g.q();){d=g.c
d=d>=0?new A.c(j+d,h.gE()):A.a2(A.b5())
a0=d.b
a1=a0.a
if(a1===B.bV||a1===B.cu)w[d.a]=a0.aOI(!0,!0)}continue}if((l.Y("\u0111i l\u1ea1i|ph\u01b0\u01a1ng ti\u1ec7n|gi\xe1 xe|di chuy\u1ec3n",!0)!=null||l.W("getting around|transport|transportation|get around",!0)!=null)&&C.ah9(l,b3)==null&&!k){j=A.a([],n)
if(l.Y("tr\xean \u0111\u1ea3o|quanh \u0111\u1ea3o",!1)==null)j.push(B.cu)
j.push(B.HU)
j.push(B.bV)
h=j.length
a2=0
for(;a2<j.length;j.length===h||(0,A.z)(j),++a2)u.$5$asked$on$price(j[a2],l,!0,i,f)
continue}a3=C.ah9(l,b3)
if(a3!=null){a4=f&&a3!==B.lg&&a3!==B.j3&&a3!==B.eX
j=a3===B.bV
h=!1
if(j||a3===B.cu)if(k)h=l.Y("t\u1eeb sa k\u1ef3|sa k\u1ef3|t\u1eeb \u0111\u1ea5t li\u1ec1n|t\u1eeb qu\u1ea3ng ng\xe3i|t\u1eeb \u0111\xe0 n\u1eb5ng",!0)!=null||l.W("sa ky|mainland|quang ngai|da nang",!0)!=null
if(h){u.$4$asked$price(B.cu,l,e,f)
u.$5$asked$on$price(B.bV,l,e,!0,f)
continue}h=!1
if(a3===B.cu)if(r)h=l.Y("t\u1eeb \u0111\xe2u|b\u1ebfn n\xe0o|c\u1ea3ng n\xe0o",!0)!=null||l.W("leave from|where from|which pier",!0)!=null
if(h){u.$4$asked$price(B.cu,l,!0,f)
u.$5$asked$on$price(B.bV,l,!0,!0,f)
continue}u.$5$asked$on$price(a3,l,e,i,a4)
if(j)j=l.Y("ng\u1ee7|ng\u1ee7 l\u1ea1i|qua \u0111\xeam|\u1edf l\u1ea1i|homestay|kh\xe1ch s\u1ea1n",!0)!=null||l.W("stay|sleep|overnight|homestay|hotel",!0)!=null
else j=!1
if(j)u.$5$asked$on$price(B.fu,l,!1,!0,!1)
continue}if(w.length!==0&&C.bUA(D.c.gZ(w).a.b,l)){j=D.c.gZ(w)
D.c.sZ(w,new C.lR(j.a,C.dU(j.b.a+", "+l.a),j.c,j.d,j.e,j.f))
continue}h=!1
if(w.length!==0){g=D.c.gZ(w).a
if(g===B.bV||g===B.cu)if(l.b.length<=7)if(!j)j=l.Y("chuy\u1ebfn|m\u1ea5y gi\u1edd|gi\u1edd n\xe0o|gi\u1edd v\u1ec1|kh\u1ee9 h\u1ed3i",!0)!=null||l.W("what time|last one|first one|return",!0)!=null
else j=h
else j=h
else j=h}else j=h
if(j){j=D.c.gZ(w)
h=j.a
g=C.dU(j.b.a+", "+l.a)
d=j.c
a1=j.d
a5=j.e
j=j.f
a6=D.c.gZ(w).c||f
D.c.sZ(w,new C.lR(h,g,d,a1,a5,j).Ta(!0,a6))
continue}if(l.Y("t\u1ef1 \u0111i|t\u1ef1 t\xfac|\u0111i t\u1ef1 t\xfac|t\u1ef1 qua|t\u1ef1 sang",!0)!=null||l.W("on my own|by myself|by ourselves|on our own|independently",!0)!=null)j=!q||b4.Y("\u0111\u1ea3o b\xe9",!0)!=null||b4.W("dao be",!0)!=null
else j=!1
if(j){u.$5$asked$on$price(B.bV,l,!0,!0,!0)
continue}j=!1
if(k)if(t.length>1)if(l.b.length<=6)if(!(l.Y(y.u,!0)!=null||l.W(y.A,!0)!=null))if(!(l.Y("trong ng\xe0y|n\u1eeda ng\xe0y|k\u1ecbp|\u0111\u1ee7",!0)!=null||l.W("day trip|half a day|enough",!0)!=null))j=l.Y("\u0111i|sang|qua|ra|t\u1edbi",!0)!=null||l.W("go to|going to|to",!0)!=null
if(j){u.$5$asked$on$price(B.bV,l,!1,!0,f)
continue}if(l.Y("\u0111\u1ee7",!0)!=null||l.W("enough",!0)!=null)a7=C.ahu(p)!=null||l.Y("ti\u1ec1n",!0)!=null||l.W("money",!0)!=null
else a7=!1
a8=a7||l.Y("h\u1ebft bao nhi\xeau|h\u1ebft kho\u1ea3ng|h\u1ebft t\u1ea7m|h\u1ebft m\u1ea5y|t\u1ed1n bao nhi\xeau|t\u1ed1n kho\u1ea3ng|t\u1ed1n c\u1ee1 n\xe0o|t\u1ed1n k\xe9m|t\u1ed5ng c\u1ed9ng|t\u1ed5ng chi ph\xed|t\u1ed5ng ti\u1ec1n|chi ph\xed|c\u1ea3 chuy\u1ebfn|tr\u1ecdn g\xf3i|c\u1ea7n bao nhi\xeau ti\u1ec1n|bao nhi\xeau l\xe0 \u0111\u1ee7|mang bao nhi\xeau",!0)!=null||l.W("total|in total|altogether|how much will it cost|how much would it cost|how much money|total cost|whole trip|will it cost|would it cost|does it cost|cost",!0)!=null
j=C.bkS(l,A.bA(2026,1,1,0,0,0,0,0))
a9=j.a!=null||j.b!=null||j.c!=null
if(f&&!a9&&l.b.length<=7&&w.length>1&&D.c.co(w,new C.bhg())){for(j=A.cU(w,0,o),h=J.ai(j.a),j=j.b,g=new A.cC(h,j);g.q();){d=g.c
d=d>=0?new A.c(j+d,h.gE()):A.a2(A.b5())
w[d.a]=d.b.Ta(!0,!0)}continue}j=!1
if(a8)if(!(l.Y("gi\xe1",!0)!=null||l.W("price|fare",!0)!=null))j=w.length!==1||D.c.gbS(w).a===B.lg||D.c.gbS(w).a===B.eX||a9
if(j){u.$4$asked$price(B.eY,l,!0,!0)
continue}if(f&&l.b.length<=7&&C.H5(l)==null&&D.c.co(C.w_(l),new C.bhh())){b0=D.c.Ke(w,new C.bhi())
if(b0>=0)w[b0]=w[b0].Ta(!0,!0)
else b1.a=!0
continue}v.push(new A.aby(w.length,l))}return new A.abA(w,v)},
mF:function mF(d,e,f,g,h,i,j,k){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j
_.w=k},
aK9:function aK9(d){this.a=d},
f7:function f7(d,e){this.a=d
this.b=e},
lR:function lR(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
bbG:function bbG(){},
bbH:function bbH(){},
bhd:function bhd(d,e){this.a=d
this.b=e},
bhe:function bhe(d){this.a=d},
bhf:function bhf(){},
bhg:function bhg(){},
bhh:function bhh(){},
bhi:function bhi(){},
bwg(d){var w,v,u,t,s=A.a([],x.s)
for(w=$.bBA().jG(0,C.bUi(d)),w=new A.kW(w.a,w.b,w.c),v=x.e;w.q();){u=w.d
t=(u==null?v.a(u):u).b[0]
t.toString
s.push(t)}return s},
bPi(d){var w,v,u,t,s,r,q,p,o=$.bvZ.h(0,d)
if(o==null){o=A.a([],x.cX)
for(w=d.split("|"),v=w.length,u=x.s,t=0;t<w.length;w.length===v||(0,A.z)(w),++t){s=C.bwg(w[t])
r=s.length
if(r!==0){r=A.a([],u)
for(q=s.length,p=0;p<s.length;s.length===q||(0,A.z)(s),++p)r.push(A.fg(s[p]))
o.push(new A.abW(D.c.L(s," ").length,r,s))}}$.bvZ.p(0,d,o)}return o},
bsg(d,e){var w,v,u=A.a([],x.s)
for(w=e.length,v=0;v<e.length;e.length===w||(0,A.z)(e),++v)u.push(A.fg(e[v]))
return new C.nC(d,e,u)},
dU(d){var w,v,u,t,s,r,q,p,o,n,m=C.bwg(d)
if($.d().a===D.b&&!D.c.b7(m,new C.aB8()))return C.bsg(d,m)
w=x.s
v=A.a([],w)
for(u=A.cU(m,0,x.N),t=J.ai(u.a),u=u.b,s=new A.cC(t,u);s.q();){r=s.c
r=r>=0?new A.c(u+r,t.gE()):A.a2(A.b5())
q=r.a
p=r.b
o=q===0?"":m[q-1]
r=A.a7("^\\d+([.,]\\d+)*$",!0,!1,!1)
n=r.b.test(o)
if(p==="k"&&n)D.c.sZ(v,A.j(D.c.gZ(v))+"k")
else{if(p==="h")r=o==="m\u1ea5y"||o==="may"||n
else r=!1
if(r)v.push("gi\u1edd")
else if((p==="nhi\xeau"||p==="nhiu")&&o==="bao")v.push("nhi\xeau")
else{r=B.auz.h(0,p)
D.c.u(v,A.a((r==null?p:r).split(" "),w))}}}return C.bsg(d,v)},
bRx(d,e){var w,v,u,t,s,r,q,p,o,n,m,l,k=A.a([],x.R)
for(w=d.length,v=e.length,u=v+1,t=x.S,s=0;s<=w;++s){r=A.bS(u,0,!1,t)
r[0]=s
k.push(r)}for(q=0;q<=v;++q)k[0][q]=q
for(u=x.X,s=1;s<=w;++s)for(t=s>1,r=s-1,p=s-2,q=1;q<=v;++q){o=q-1
n=d[r]===e[o]?0:1
m=k[r]
l=D.c.dl(A.a([m[q]+1,k[s][o]+1,m[o]+n],u),new C.bd5())
m=!1
if(t)if(q>1){m=q-2
o=d[r]===e[m]&&d[p]===e[o]&&k[p][m]+1<l}else o=m
else o=m
if(o)l=k[p][q-2]+1
k[s][q]=l}return k[w][v]},
bRK(d,e){var w,v,u,t,s,r,q,p,o={}
o.a=!1
w=A.a([],x.s)
for(v=A.cU(d.b,0,x.N),u=J.ai(v.a),v=v.b,t=new A.cC(u,v),s=d.c;t.q();){r={}
q=t.c
q=q>=0?new A.c(v+q,u.gE()):A.a2(A.b5())
p=C.bP5(s[q.a],e)
r.a=null
if(p!=null){r.a=p
w.push(new C.bdM(o,r).$0())}else w.push(q.b)}return o.a?D.c.L(w," "):null},
bP5(d,e){var w,v,u,t,s,r,q,p,o,n,m=d.length,l=!0
if(m>=3)if(!e.n(0,d)){l=A.a7("\\d",!0,!1,!1)
l=l.b.test(d)}if(l)return null
w=m>=8?2:1
v=w+1
for(l=A.ds(e,e.r,A.y(e).c),u=m<5,t=l.$ti.c,s=x.s,r=null;l.q();){q=l.d
p=q==null?t.a(q):q
q=p.length
if(Math.abs(q-m)>w||p[0]!==d[0])continue
if(u){if(q===m){q=A.a(p.split(""),s)
D.c.hY(q)
q=D.c.ne(q)
o=A.a(d.split(""),s)
D.c.hY(o)
o=q===D.c.ne(o)
q=o}else q=!1
q=!q}else q=!1
if(q)continue
n=C.bRx(d,p)
if(n<v){v=n
r=p}}return r},
nC:function nC(d,e,f){var _=this
_.a=d
_.b=e
_.c=f
_.d=$},
aB8:function aB8(){},
aB9:function aB9(d){this.a=d},
bd5:function bd5(){},
bdM:function bdM(d,e){this.a=d
this.b=e},
wH:function wH(d){this.a=d},
Pw:function Pw(d,e,f,g){var _=this
_.d=d
_.e=e
_.f=f
_.r=$
_.w=g
_.c=_.a=null},
aQ6:function aQ6(){},
aQ8:function aQ8(d,e){this.a=d
this.b=e},
aQ7:function aQ7(d){this.a=d},
aQa:function aQa(d){this.a=d},
aQb:function aQb(){},
aQ9:function aQ9(d,e){this.a=d
this.b=e},
aQ5:function aQ5(d){this.a=d},
Ug:function Ug(d){this.a=d},
afg:function afg(d,e){var _=this
_.d=$
_.f1$=d
_.c2$=e
_.c=_.a=null},
b7L:function b7L(d){this.a=d},
b7K:function b7K(d){this.a=d},
Vv:function Vv(){},
bOl(d){var w,v,u=A.cJ(d,0,null)
if(u.geM()==="https")return D.tr
w=u.gcp()
$label0$0:{if("/map"===w){v=D.ty
break $label0$0}if("/trip/edit"===w){v=D.ha
break $label0$0}if("/booking"===w){if(u.ge0().h(0,"seg")==="tau")v="ferry"
else{v=u.ge0().h(0,"seg")
if(v==null)v=""}v=A.f5(D.cj,x.k).h(0,v)
v=v==null?null:v.e
if(v==null)v=B.AF
break $label0$0}v=B.AF
break $label0$0}return v},
blK(d){return A.j7(A.j7(d,A.a7("((\u0110T|phone|call) )?0\\d{2,3} \\d{3} \\d{3,4}",!0,!1,!1),new C.bao(),null),A.a7("(\u0111|VND) / ",!0,!1,!1),new C.bap(),null)},
bTB(d){var w,v,u,t,s,r,q=null,p=x.p,o=A.a([],p)
for(w=d.split("\n"),v=w.length,u=!1,t=0;t<v;++t){s=w[t]
r=D.d.ak(s)
if(r.length===0){u=o.length!==0
continue}if(u)o.push(D.z)
if(D.d.a7(s,"# ")){r=A.f(D.d.bT(s,2),q,q,q,q,B.wi.aaC(D.b4,D.y),q,q,q)
o.push(new A.P(B.YL,new A.aM(new A.rg(q,q,q,q,q,q,q,q,!0,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),!1,!1,!1,!1,r,q),q))}else if(D.d.a7(s,"\u2022")){r=o.length===0||D.c.gZ(o) instanceof A.bL?0:4
o.push(new A.P(new A.N(0,r,0,0),A.a4(A.a([B.a0I,new A.d_(1,D.ap,A.f(C.blK(D.d.ak(D.d.bT(s,1))),q,q,q,q,B.wi,q,q,q),q)],p),D.q,D.f,D.i,0),q))}else if(D.d.a7(s," "))o.push(new A.P(B.ZG,A.f(C.blK(r),q,q,q,q,B.b1A,q,q,q),q))
else o.push(A.f(C.blK(s),q,q,q,q,B.wi,q,q,q))
u=!1}return o},
B9:function B9(d,e){this.c=d
this.a=e},
a2i:function a2i(d,e){this.c=d
this.a=e},
aCJ:function aCJ(){},
aCK:function aCK(d,e){this.a=d
this.b=e},
aCL:function aCL(d,e){this.a=d
this.b=e},
bao:function bao(){},
bap:function bap(){},
Al:function Al(d,e,f,g,h,i){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.r=h
_.a=i},
bvu(d,e,f){var w=D.h.aM(14-e,12),v=f+4800-w
return d+D.h.aM(153*(e+12*w-3)+2,5)+365*v+D.h.aM(v,4)-D.h.aM(v,100)+D.h.aM(v,400)-32045},
AC(a1){var w,v,u=a1/1236.85,t=u*u,s=t*u,r=Math.sin((166.56+132.87*u-0.009173*t)*0.017453292519943295),q=359.2242+29.10535608*a1-0.0000333*t-0.00000347*s,p=306.0253+385.81691806*a1+0.0107306*t+0.00001236*s,o=21.2964+390.67050646*a1-0.0016528*t-0.00000239*s,n=Math.sin(q*0.017453292519943295),m=Math.sin(0.03490658503988659*q),l=Math.sin(p*0.017453292519943295),k=Math.sin(0.03490658503988659*p),j=Math.sin(0.05235987755982989*p),i=Math.sin(0.03490658503988659*o),h=Math.sin(0.017453292519943295*(q+p)),g=Math.sin(0.017453292519943295*(q-p)),f=2*o,e=Math.sin(0.017453292519943295*(f+q)),d=Math.sin(0.017453292519943295*(f-q)),a0=Math.sin(0.017453292519943295*(f+p))
f=Math.sin(0.017453292519943295*(f-p))
w=Math.sin(0.017453292519943295*(2*p+q))
v=u<-11?0.001+0.000839*u+0.0002261*t-0.00000845*s-81e-9*u*s:-0.000278+0.000265*u+0.000262*t
return D.e.cv(2415020.75933+29.53058868*a1+0.0001178*t-155e-9*s+0.00033*r+((0.1734-0.000393*u)*n+0.0021*m-0.4068*l+0.0161*k-0.0004*j+0.0104*i-0.0051*h-0.0074*g+0.0004*e-0.0004*d-0.0006*a0+0.001*f+0.0005*w)-v+0.5+0.2916666666666667)},
blS(d){var w=(d-2451545.5-0.2916666666666667)/36525,v=w*w,u=357.5291+35999.0503*w-0.0001559*v-48e-8*w*v,t=(280.46645+36000.76983*w+0.0003032*v+((1.9146-0.004817*w-0.000014*v)*Math.sin(0.017453292519943295*u)+(0.019993-0.000101*w)*Math.sin(0.03490658503988659*u)+0.00029*Math.sin(0.05235987755982989*u)))*0.017453292519943295
return D.e.cv((t-6.283185307179586*D.e.cv(t/6.283185307179586))/3.141592653589793*6)},
ah1(d){var w=D.e.cv((C.bvu(31,12,d)-2415021)/29.530588853),v=C.AC(w)
return C.blS(v)>=9?C.AC(w-1):v},
bvB(d){var w,v=D.e.cv((d-2415021.076998695)/29.530588853+0.5),u=C.blS(C.AC(v+1)),t=1
do{++t
w=C.blS(C.AC(v+t))
if(w!==u&&t<14){u=w
continue}else break}while(!0)
return t-1},
bhy(d){var w,v,u,t,s,r,q,p,o=C.bvu(A.ab(d),A.a1(d),A.ao(d)),n=D.e.cv((o-2415021.076998695)/29.530588853),m=C.AC(n+1)
if(m>o)m=C.AC(n)
w=C.ah1(A.ao(d))
if(w>=m){v=A.ao(d)
u=C.ah1(A.ao(d)-1)
t=w
w=u}else{v=A.ao(d)+1
t=C.ah1(A.ao(d)+1)}s=D.h.aM(m-w,29)
r=s+11
q=!1
if(t-w>365){p=C.bvB(w)
if(s>=p){r=s+10
q=s===p}}if(r>12)r-=12
if(r>=11&&s<4)--v
return new A.ac0([o-m+1,q,r,v])},
pG(d,e,f){var w,v,u,t,s,r,q,p=e<11,o=C.ah1(p?f-1:f),n=C.ah1(p?f:f+1),m=D.e.cv(0.5+(o-2415021.076998695)/29.530588853),l=e-11
if(l<0)l+=12
p=m+(n-o>365&&l>=C.bvB(o)?l+1:l)
w=C.AC(p)
if(d<1||w+d-1>=C.AC(p+1))return null
v=w+d-1+32044
u=D.h.aM(4*v+3,146097)
t=v-D.h.aM(u*146097,4)
s=D.h.aM(4*t+3,1461)
r=t-D.h.aM(1461*s,4)
q=D.h.aM(5*r+2,153)
p=D.h.aM(q,10)
return A.bA(u*100+s-4800+p,q+3-12*p,r-D.h.aM(153*q+2,5)+1,0,0,0,0,0)},
beP(d){return B.aqQ[D.h.a_(d+6,10)]+" "+B.a9T[D.h.a_(d+8,12)]},
ahu(d){var w,v,u,t,s,r=A.bx8(d.toLowerCase()),q=A.a7("\\d{1,3}(?:[.,]\\d{3})+",!0,!1,!1).dd(r)
if(q!=null){w=q.b[0]
w.toString
v=A.a7("[.,]",!0,!1,!1)
return A.cw(A.bv(w,v,""),null)}u=A.a7("(\\d+(?:[.,]\\d+)?)\\s*(tri\u1ec7u|trieu|tr|million|mil|thousand|ngh\xecn|nghin|ng\xe0n|ngan|k)(?![\\p{L}])",!0,!1,!0).dd(r)
if(u!=null){w=u.b
v=w[2]
v.toString
t=D.d.a7(v,A.a7("tr|mil",!0,!1,!1))?1e6:1000
w=w[1]
w.toString
return D.e.aA(A.H1(A.bv(w,",","."))*t)}s=A.a7("\\d{5,9}",!0,!1,!1).dd(r)
if(s==null)w=null
else{w=s.b[0]
w.toString
w=A.cw(w,null)}return w},
bUy(d){var w,v,u,t,s,r=null,q="Call 112",p=!(d.Y("\u0111i\u1ec7n tho\u1ea1i|m\xe1y \u1ea3nh|\u0111\u1ed3|d\xe9p|gi\xe0y|ch\xeca kh\xf3a|v\xed|k\xednh|balo|ba l\xf4|t\xfai|m\u0169|n\xf3n|h\xe0nh l\xfd|vali",!0)!=null||d.W("phone|camera|keys|key|wallet|bag|glasses|shoes|hat|luggage|passport",!0)!=null),o=!1
if(p)if(!(d.Y("n\u01b0\u1edbc cu\u1ed1n",!0)!=null&&d.Y("ng\u01b0\u1eddi|con|b\xe9|em b\xe9|tr\u1ebb|ch\xe1u|b\u1ea1n t\xf4i|b\u1ea1n m\xecnh|v\u1ee3|ch\u1ed3ng|m\u1eb9|m\xe1|ba|b\u1ed1|\xf4ng|b\xe0|anh|ch\u1ecb|em t\xf4i|ng\u01b0\u1eddi nh\xe0|kh\xe1ch",!0)!=null))if(!(d.Y("b\u1ecb s\xf3ng cu\u1ed1n|s\xf3ng cu\u1ed1n|b\u1ecb s\xf3ng \u0111\xe1nh|b\u1ecb cu\u1ed1n tr\xf4i|cu\u1ed1n ra bi\u1ec3n|tr\xf4i ra bi\u1ec3n",!0)!=null||d.W("swept away|swept out|fell overboard|man overboard",!0)!=null)){if(d.Y("r\u01a1i xu\u1ed1ng|r\u1edbt xu\u1ed1ng|ng\xe3 xu\u1ed1ng|t\xe9 xu\u1ed1ng",!0)!=null||d.W("fell into|fell in|falls into|fallen into",!0)!=null)if(d.Y("bi\u1ec3n|n\u01b0\u1edbc",!0)!=null||d.W("sea|water|ocean",!0)!=null)o=d.Y("ng\u01b0\u1eddi|con|b\xe9|em b\xe9|tr\u1ebb|ch\xe1u|b\u1ea1n t\xf4i|b\u1ea1n m\xecnh|v\u1ee3|ch\u1ed3ng|m\u1eb9|m\xe1|ba|b\u1ed1|\xf4ng|b\xe0|anh|ch\u1ecb|em t\xf4i|ng\u01b0\u1eddi nh\xe0|kh\xe1ch|t\xf4i|m\xecnh",!0)!=null||d.W("someone|somebody|child|kid|son|daughter|baby|friend|wife|husband|mother|father|person|man|woman|he|she|i|we",!0)!=null}else o=!0
else o=!0
if(o)return C.ahg(C.dU("\u0111u\u1ed1i n\u01b0\u1edbc drowning"),B.aeN)
if(d.Y("d\u1ecb \u1ee9ng|n\u1ed5i m\u1ec1 \u0111ay|n\u1ed5i m\u1ea9n|ph\xe1t ban",!0)!=null||d.W("allergy|allergies|allergic|hives|anaphylaxis",!0)!=null){p=$.d()
o=p.a===D.b
w=o?"If you already itch or have a rash, stop eating and go to the Medical Center near B\u1ebfn \u0110\xecnh port. Trouble breathing, swollen lips or face, or dizziness: call 115 now.":"\u0110\xe3 ng\u1ee9a, n\u1ed5i m\u1ea9n th\xec ng\u1eebng \u0103n v\xe0 t\u1edbi Trung t\xe2m Y t\u1ebf g\u1ea7n c\u1ea3ng B\u1ebfn \u0110\xecnh. Kh\xf3 th\u1edf, s\u01b0ng m\xf4i hay m\u1eb7t, cho\xe1ng: g\u1ecdi 115 ngay."
v=o?"Before you order, tell the restaurant what you are allergic to. Ask about sauces, broth and shared pans too, because island dishes often contain shrimp, fish or fish sauce.":"Tr\u01b0\u1edbc khi g\u1ecdi m\xf3n, n\xf3i r\xf5 v\u1edbi qu\xe1n b\u1ea1n d\u1ecb \u1ee9ng g\xec. H\u1ecfi c\u1ea3 n\u01b0\u1edbc ch\u1ea5m, n\u01b0\u1edbc d\xf9ng v\xe0 ch\u1ea3o n\u1ea5u chung, v\xec m\xf3n \u1edf \u0111\u1ea3o hay c\xf3 t\xf4m, c\xe1, m\u1eafm."
if(d.Y("\u0103n g\xec|\u0103n \u0111\u01b0\u1ee3c g\xec|\u0103n \u1edf \u0111\xe2u|qu\xe1n|nh\xe0 h\xe0ng|m\xf3n n\xe0o|m\xf3n g\xec|g\u1ecdi m\xf3n",!0)!=null||d.W("what can i eat|eat|restaurant|restaurants|food|menu|dish|dishes",!0)!=null)u=!(d.Y("n\u1ed5i m\u1ea9n|n\u1ed5i m\u1ec1 \u0111ay|ph\xe1t ban|ng\u1ee9a|s\u01b0ng|kh\xf3 th\u1edf|b\u1ecb sao|l\xe0m sao",!0)!=null||d.W("reaction|rash|hives|swollen|itchy|breathe",!0)!=null)
else u=!1
o=u?v+"\n\n"+w:w+"\n\n"+v
t=u?B.an5:D.p
s=A.a([C.VJ(),C.ti()],x.n)
return new C.bF(o,r,"/map?point=health_center",t,s,p.a===D.b?B.ob:B.oc,r,r,r)}if(d.W("broke|broken|fractured|sprained|dislocated",!0)!=null&&d.W("leg|arm|ankle|wrist|bone|foot|hand|finger|knee|shoulder",!0)!=null)return C.ahg(d,B.ak9)
if(p)p=d.Y("b\u1ecb l\u1ea1c|\u0111i l\u1ea1c|l\u1ea1c m\u1ea5t|l\u1ea1c \u0111\u01b0\u1eddng|l\u1ea1c con|kh\xf4ng t\xecm th\u1ea5y con|kh\xf4ng th\u1ea5y con|kh\xf4ng t\xecm th\u1ea5y b\xe9|kh\xf4ng th\u1ea5y b\xe9",!0)!=null||d.W("got lost|get lost|am lost|is lost|are lost|lost my way|is missing|lost my child|lost my son|lost my daughter|lost my kid|find my child|find my son|find my daughter|find my kid|find my friend",!0)!=null
else p=!1
if(p){if(d.Y("con|b\xe9|em b\xe9|tr\u1ebb|ch\xe1u|v\u1ee3|ch\u1ed3ng|m\u1eb9|m\xe1|b\u1ed1|\xf4ng|b\xe0|ng\u01b0\u1eddi nh\xe0|b\u1ea1n t\xf4i|b\u1ea1n m\xecnh|em t\xf4i|ng\u01b0\u1eddi",!0)!=null||d.W("child|kid|son|daughter|baby|friend|wife|husband|mother|father",!0)!=null){p=$.d()
o=p.a===D.b
t=o?"Call L\xfd S\u01a1n police at 0255 3867 231 or 113 now. Near the sea or a cliff, call 112 too.\n\n\u2022 One person stays where you last saw them, the others search\n\u2022 Ask people nearby and the place where you stay to help\n\u2022 Give the age and clothes, and show a recent photo":"G\u1ecdi ngay C\xf4ng an L\xfd S\u01a1n 0255 3867 231 ho\u1eb7c 113. G\u1ea7n bi\u1ec3n, v\xe1ch \u0111\xe1 th\xec g\u1ecdi th\xeam 112.\n\n\u2022 M\u1ed9t ng\u01b0\u1eddi \u0111\u1ee9ng y\xean \u1edf ch\u1ed7 th\u1ea5y l\u1ea7n cu\u1ed1i, ng\u01b0\u1eddi kh\xe1c \u0111i t\xecm\n\u2022 Nh\u1edd ng\u01b0\u1eddi xung quanh v\xe0 n\u01a1i b\u1ea1n \u0111ang \u1edf c\xf9ng t\xecm\n\u2022 N\xf3i r\xf5 tu\u1ed5i, m\xe0u \xe1o, v\xe0 \u0111\u01b0a \u1ea3nh m\u1edbi ch\u1ee5p"
s=C.buZ()
s=A.a([s,new A.fN(o?q:"G\u1ecdi 112","112")],x.n)
o=new C.bF(t,r,"/map?point=util_police",D.p,s,p.a===D.b?B.acz:B.ajA,r,r,r)
p=o}else{p=$.d()
o=p.a===D.b
t=o?'Stop somewhere safe, open the Map and tap the location button to see where you are. Tap the place you want and choose "Directions".\n\nIf it is dark, or you are on a mountain or near a cliff, do not push on. Call 112 or L\xfd S\u01a1n police at 0255 3867 231 and say what landmark you can see.':'D\u1eebng \u1edf ch\u1ed7 an to\xe0n r\u1ed3i m\u1edf B\u1ea3n \u0111\u1ed3, b\u1ea5m n\xfat v\u1ecb tr\xed \u0111\u1ec3 bi\u1ebft b\u1ea1n \u0111ang \u1edf \u0111\xe2u. B\u1ea5m t\xean n\u01a1i c\u1ea7n t\u1edbi, ch\u1ecdn "Ch\u1ec9 \u0111\u01b0\u1eddng".\n\nTr\u1eddi t\u1ed1i, \u1edf tr\xean n\xfai ho\u1eb7c g\u1ea7n v\xe1ch \u0111\xe1 th\xec \u0111\u1eebng c\u1ed1 \u0111i ti\u1ebfp. G\u1ecdi 112 ho\u1eb7c C\xf4ng an L\xfd S\u01a1n 0255 3867 231, n\xf3i m\u1ed1c b\u1ea1n nh\xecn th\u1ea5y.'
o=o?q:"G\u1ecdi 112"
o=A.a([new A.fN(o,"112"),C.buZ()],x.n)
o=new C.bF(t,r,"/map",D.p,o,p.a===D.b?B.ag5:B.akc,r,r,r)
p=o}return p}return r},
buZ(){return new A.fN($.d().a===D.b?"Call L\xfd S\u01a1n police":"G\u1ecdi C\xf4ng an L\xfd S\u01a1n","0255 3867 231")}},B,H,I,E
J=c[1]
A=c[0]
D=c[2]
G=c[15]
F=c[17]
C=a.updateHolder(c[5],C)
B=c[13]
H=c[16]
I=c[9]
E=c[14]
C.jM.prototype={}
C.hX.prototype={}
C.kq.prototype={
K(){return"FerryPart."+this.b}}
C.kI.prototype={}
C.akw.prototype={
anY(d){var w,v,u,t,s,r,q,p,o,n
for(w=this.a,v=w.length,u=this.c,t=this.b,s=0;s<w.length;w.length===v||(0,A.z)(w),++s){r=w[s]
for(q=r.d,q=A.lw(q,A.J(q).c),p=A.y(q),o=new A.js(q,q.r,p.i("js<1>")),o.c=q.e,p=p.c;o.q();){q=o.d
if(q==null)q=p.a(q)
n=t.h(0,q)
t.p(0,q,(n==null?0:n)+1)}for(q=r.e,q=A.lw(q,A.J(q).c),p=A.y(q),o=new A.js(q,q.r,p.i("js<1>")),o.c=q.e,p=p.c;o.q();){q=o.d
if(q==null)q=p.a(q)
n=u.h(0,q)
u.p(0,q,(n==null?0:n)+1)}}},
aQD(b0){var w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6=null,a7=A.a([],x.u),a8=x.N,a9=A.aA(a8)
for(a8=A.cU(b0.b,0,a8),w=J.ai(a8.a),a8=a8.b,v=new A.cC(w,a8),u=this.a,t=this.b,s=b0.c,r=this.c;v.q();){q=v.c
q=q>=0?new A.c(a8+q,w.gE()):A.a2(A.b5())
p=q.b
o=$.d().a===D.b
if(o)n=B.Nb
else n=b0.gyb()?$.bnn():$.bi7()
m=!0
if(!n.n(0,p))if(a9.H(0,p)){n=A.a7("^\\d+$",!0,!1,!1)
n=n.b.test(p)}else n=m
else n=m
if(n)continue
n=!o
l=!n||b0.gyb()
k=o?s[q.a]:p
if(b0.gyb()&&n&&k.length<3)continue
q=(l?r:t).h(0,k)
if(q==null)q=0
a7.push(new A.abX(l,Math.log((u.length+1)/(q+0.5)),k))}if(a7.length===0)return a6
j=D.c.hs(a7,0,new C.akx(),x.cb)
for(a8=u.length,i=a6,h=0,g=0;g<u.length;u.length===a8||(0,A.z)(u),++g){f=u[g]
for(w=a7.length,v=f.d,t=f.e,e=a6,d=0,a0=0,a1=0;s=a7.length,a1<s;a7.length===w||(0,A.z)(a7),++a1){a2=a7[a1]
s=a2.a?t:v
a3=D.c.eH(s,a2.c)
if(a3<0){e=a6
continue}++a0
d+=a2.b
if(e!=null&&a3===e+1)d+=1.5
e=a3}if(s===1)a4=a0===1&&D.c.gbS(a7).b>4
else a4=a0>=2&&d/j>=0.7&&d>=6.5
if(!a4)continue
a5=d-v.length/120
if(a5>h){h=a5
i=f}}return i}}
C.no.prototype={
K(){return"LiveTopic."+this.b}}
C.dK.prototype={
XQ(d,e){var w,v,u,t,s,r,q,p=this,o=e?p.z:p.y
if(o.length!==0)w=e?d.W(o,!0)!=null:d.Y(o,!0)!=null
else w=!1
if(w)return 0
v=e?p.x:p.w
for(w=v.length,u=0,t=0;s=v.length,t<s;v.length===w||(0,A.z)(v),++t){r=d.Uu(v[t],e,s>1)
if(r==null)return 0
u+=r.c+6}w=e?p.r.c:p.a
s=w.length
t=0
for(;t<w.length;w.length===s||(0,A.z)(w),++t){q=d.W(w[t],e)
q=q==null?null:q.c
u+=q==null?0:q}return u},
aht(d){return this.XQ(d,!1)}}
C.kw.prototype={
ged(){var w,v=this.b
if(v==null)v=null
else{w=v.b
v=v.CW.a
v=$.d().a===D.b?v:w}return D.c.gN((v==null?this.c.gdm():v).split(" ("))},
goA(){var w=this.c
w=w==null?null:w.r
if(w==null){w=this.b
w=(w==null?null:w.Q)===D.dF}return w},
gF(d){return this.e}}
C.ib.prototype={
K(){return"Aspect."+this.b}}
C.bF.prototype={
Tc(d,e,f){var w=this,v=e==null?w.a:e,u=f==null?w.d:f,t=d==null?w.r:d
return new C.bF(v,w.b,w.c,u,w.e,w.f,t,w.w,w.x)},
aOl(d){return this.Tc(null,d,null)},
aOu(d){return this.Tc(null,null,d)},
aOi(d){return this.Tc(d,null,null)}}
C.q2.prototype={}
C.Bj.prototype={
uH(d){return this.ah4(d)},
ah4(d){var w=0,v=A.w(x.y),u,t=this,s,r,q,p,o,n,m,l,k
var $async$uH=A.x(function(e,f){if(e===1)return A.t(f,v)
while(true)switch(w){case 0:w=4
return A.l(t.l_(C.dU(d)),$async$uH)
case 4:w=3
return A.l(t.I7(f),$async$uH)
case 3:l=f
k=l.r
if(k!=null){t.e=k
t.f=l.w}k=t.gar2()
s=l.a
r=l.b
q=l.c
q=q==null?null:k.$1(q)
p=l.d
o=A.J(p).i("a0<1,h>")
o=A.W(new A.a0(p,k,o),!0,o.i("az.E"))
k=l.e
p=l.f
n=l.x
m=A.aA(x.N)
if(q!=null)m.H(0,q)
m.u(0,o)
u=new C.q2(s,r,!1,A.W(m,!0,m.$ti.c),k,p,n)
w=1
break
case 1:return A.u(u,v)}})
return A.v($async$uH,v)},
ar3(d){var w,v,u=null,t=A.cJ(d,0,u)
if(t.gcp()!=="/trip/edit")return d
w=x.N
w=A.dF(t.ge0(),w,w)
w.u(0,A.cJ(this.r.gxP(),0,u).ge0())
v=t.gcp()
return A.mS(u,u,v,u,u,w.a===0?u:w,u,u).gmI()},
aGw(d,e){var w,v,u,t,s,r,q,p=this,o=null,n=A.aA(x.Q)
for(w=e.length,v=0;v<e.length;e.length===w||(0,A.z)(e),++v)n.H(0,e[v].a)
u=C.bkS(d,p.d.$0())
if(d.Y("v\u1ec1|r\u1eddi \u0111\u1ea3o",!0)!=null||d.W("back|return|leave the island",!0)!=null)u=u.agd()
if(u.a==null){n=n.jQ(B.aT6)
n=n.gar(n)}else n=!1
if(n)u=u.agd()
t=C.ahq(d)
n=t.b
if(n!==t.a)p.w=n
else if(d.Y("l\xfd s\u01a1n",!1)!=null||D.c.b7(C.w_(d),new C.akG()))p.w=null
s=A.cy(new A.C(e,new C.akH(),A.J(e).i("C<1>")))
r=C.H5(d)
if(r!=null){n=r.c==="stay"
q=r}else{q=o
n=!1}if(n)u=u.bu(new C.mF(o,o,o,!1,!1,o,A.n0(q),q.a))
else{if(s!=null){n=s.f
n=(n==null?p.w:n)!=null}else n=!1
if(n){n=s.f
u=u.bu(new C.mF(o,o,o,!1,!1,o,n==null?p.w:n,o))}}p.r=p.r.bu(u)
return u},
I7(d){return this.aLZ(d)},
aLZ(d){var w=0,v=A.w(x.D),u,t=this,s,r
var $async$I7=A.x(function(e,f){if(e===1)return A.t(f,v)
while(true)switch(w){case 0:if(d.r==="\u0110\u1ea3o B\xe9"){s=$.d().a===D.b?"how do I get to":"\u0111\u01b0\u1eddng \u0111i th\u1ebf n\xe0o"
s=d.w!==s}else s=!0
if(s){u=d
w=1
break}s=$.d().a===D.b?y.m:y.T
if(D.d.a7(d.a,s)){u=d
w=1
break}r=d
w=3
return A.l(t.rJ(),$async$I7)
case 3:u=t.a_i(r,f)
w=1
break
case 1:return A.u(u,v)}})
return A.v($async$I7,v)},
a_i(d,e){var w=A.cQ(this.d.$0())
if((e==null?null:e.jx(w,w))!==D.cs)return d
return d.aOl(($.d().a===D.b?y.m:y.T)+"\n\n"+d.a)},
l_(d){return this.aGL(d)},
aGL(a6){var w=0,v=A.w(x.D),u,t=this,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5
var $async$l_=A.x(function(a7,a8){if(a7===1)return A.t(a8,v)
while(true)switch(w){case 0:if(a6.b.length===0){s=$.d().a===D.b
r=s?y.b:y.D
u=new C.bF(r,null,null,D.p,B.a1,s?B.BG:B.BH,null,null,null)
w=1
break}q=C.bUy(a6)
if(q!=null){u=q
w=1
break}p=C.boE(a6)
if(p!=null){u=C.ahg(a6,p)
w=1
break}o=C.bD3(a6)
if(o!=null){u=o
w=1
break}w=C.bwz(a6)?3:4
break
case 3:t.x=B.u9
a4=C
w=5
return A.l(t.t3(),$async$l_)
case 5:u=a4.bhV(a8,a6,t.d.$0())
w=1
break
case 4:w=6
return A.l(t.Ao(a6),$async$l_)
case 6:n=a8
if(n!=null){u=n
w=1
break}a6=t.aK3(a6)
if(a6.Y("c\u1ea5m t\xe0u|ng\u01b0ng t\xe0u|ng\u1eebng t\xe0u",!0)!=null||a6.W("ferries stop",!0)!=null)s=a6.Y("c\u1ea5p m\u1ea5y|c\u1ea5p bao nhi\xeau|m\u1ea5y m\xe9t|bao nhi\xeau m\xe9t|ai quy\u1ebft",!0)!=null||a6.W("who decides",!0)!=null
else s=!1
w=s?7:8
break
case 7:w=9
return A.l(t.j2(a6),$async$l_)
case 9:m=a8
if(m!=null){u=m
w=1
break}case 8:l=C.bTW(a6,t.w)
s=l.a
k=t.aGw(a6,s)
w=10
return A.l(t.A7(a6,l,k),$async$l_)
case 10:j=a8
if(j!=null){u=j
w=1
break}s=s.length===0
if(s)t.x=B.u9
r=!1
if(s)if(k.c!=null)s=a6.Y("\u0111i \u0111\u01b0\u1ee3c kh\xf4ng|\u0111\u01b0\u1ee3c kh\xf4ng|\u0111\u1ee7 kh\xf4ng|c\xf3 \u0111\u1ee7|\u0111\u1ee7",!0)!=null||a6.W("enough|can i visit|can i go",!0)!=null
else s=r
else s=r
if(s){u=t.O2(a6,A.a([new C.lR(B.eY,a6,!1,!1,!1,null)],x.O))
w=1
break}i=t.FX(a6,t.e,t.f)
w=i!=null?11:12
break
case 11:w=13
return A.l(t.j2(C.dU(i)),$async$l_)
case 13:h=a8
if(h!=null){u=h
w=1
break}case 12:w=14
return A.l(t.z6(a6),$async$l_)
case 14:g=a8
if(g!=null){u=g
w=1
break}w=15
return A.l(t.j2(a6),$async$l_)
case 15:f=a8
if(f!=null){u=f
w=1
break}e=C.boG(a6)
if(e!=null){u=e
w=1
break}s=$.d()
if(s.a===D.b){r=$.boH
if(r==null){r=C.boD()
$.boH=r}}else{r=$.boI
if(r==null){r=C.boD()
$.boI=r}}d=C.bRK(a6,r)
w=d!=null?16:17
break
case 16:a0=C.dU(d)
a1=C.boE(a0)
if(a1!=null){u=C.ahg(a0,a1)
w=1
break}w=18
return A.l(t.j2(a0),$async$l_)
case 18:a2=a8
if(a2!=null){u=a2
w=1
break}a3=C.boG(a0)
if(a3!=null){u=a3
w=1
break}case 17:r=C.bD4(a6)
w=r==null?19:20
break
case 19:a4=C
a5=a6
w=21
return A.l(t.vL(),$async$l_)
case 21:r=a4.bSO(a5,a8,t.d.$0())
case 20:if(r==null){s=s.a===D.b
r=s?y.b:y.D
r=new C.bF(r,null,null,D.p,B.a1,s?B.BG:B.BH,null,null,null)
s=r}else s=r
u=s
w=1
break
case 1:return A.u(u,v)}})
return A.v($async$l_,v)},
Ao(d){return this.aFB(d)},
aFB(d){var w=0,v=A.w(x.Z),u,t=this,s,r,q,p,o,n,m
var $async$Ao=A.x(function(e,f){if(e===1)return A.t(f,v)
while(true)switch(w){case 0:q=d.b
p=!1
if(q.length<=8)if(d.Y("m\u1eb7t tr\u1eddi l\u1eb7n|m\u1eb7t tr\u1eddi m\u1ecdc",!0)!=null||d.W("sunset|sunrise",!0)!=null)p=d.Y("m\u1ea5y gi\u1edd|l\xfac n\xe0o|khi n\xe0o|bao gi\u1edd",!0)!=null||d.W("what time|when",!0)!=null
if(p){u=C.bmF(D.c.L(q," "),t.d.$0(),t.r)
w=1
break}p=t.d
s=C.GZ(d,p.$0())
r=!1
if(q.length<=8)if(s!=null)if(d.Y("m\u01b0a|n\u1eafng|th\u1eddi ti\u1ebft|s\xf3ng|gi\xf3",!0)!=null||d.W("rain|raining|sunny|weather|waves|windy",!0)!=null)q=!(d.Y("t\xe0u|ca n\xf4|v\xe9|c\u1ea3ng|\u0111i \u0111\xe2u|l\xe0m g\xec|ch\u01a1i g\xec|m\u1eb7c g\xec|mang g\xec|\u0103n|tour|l\u1eb7n|t\u1eafm|c\xe2u|\u0111i \u0111\u01b0\u1ee3c|c\xf3 n\xean",!0)!=null||d.W("ferry|ferries|boat|ticket|wear|do|go|swim|eat|tour",!0)!=null)
else q=r
else q=r
else q=r
w=q?3:4
break
case 3:o=C
w=5
return A.l(t.t3(),$async$Ao)
case 5:u=o.bhV(f,d,p.$0())
w=1
break
case 4:if(s!=null)q=d.Y("c\xf2n v\xe9|c\xf3 v\xe9|c\xf2n bao nhi\xeau v\xe9|h\u1ebft v\xe9|c\xf2n gh\u1ebf|c\xf2n bao nhi\xeau gh\u1ebf|c\xf2n bao nhi\xeau ch\u1ed7 chuy\u1ebfn|c\xf2n ch\u1ed7 chuy\u1ebfn",!0)!=null||d.W("seats left|tickets left|seats available|tickets available|any seats|any tickets|sold out",!0)!=null
else q=!1
w=q?6:7
break
case 6:o=C
n=B.ax
m=d
w=8
return A.l(t.rJ(),$async$Ao)
case 8:u=o.bx3(n,m,f,p.$0())
w=1
break
case 7:u=null
w=1
break
case 1:return A.u(u,v)}})
return A.v($async$Ao,v)},
j2(d){return this.aKO(d)},
aKO(a6){var w=0,v=A.w(x.Z),u,t=this,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5
var $async$j2=A.x(function(a7,a8){if(a7===1)return A.t(a8,v)
while(true)switch(w){case 0:if(C.ahq(a6).b)s=a6.Y("s\u1ed1t|b\u1ecb s\u1ed1t|\u1ed1m|b\u1ecb \u1ed1m|b\u1ecb th\u01b0\u01a1ng|ng\u1ed9 \u0111\u1ed9c|\u0111au b\u1ee5ng",!0)!=null||a6.W("fever|sick|injured|hurt",!0)!=null
else s=!1
w=s?3:4
break
case 3:s=D.c.L(a6.b," ")
r=A.a7("(?:\u1edf |tr\xean |on |in )?(?:\u0111\u1ea3o b\xe9|dao be|\u0111\u1ea3o nh\u1ecf|small island|an b\xecnh)",!0,!1,!1)
w=5
return A.l(t.j2(C.dU(D.d.ak(A.bv(s,r," ")))),$async$j2)
case 5:q=a8
if(q!=null){u=q
w=1
break}case 4:if(a6.Y("tin t\u1ee9c|tin m\u1edbi|tin m\u1edbi nh\u1ea5t|tin g\xec m\u1edbi|c\xf3 tin g\xec|tin g\xec|tin n\xf3ng|b\u1ea3n tin|th\u1eddi s\u1ef1|c\xf3 g\xec m\u1edbi|c\xf3 g\xec hot|b\xe1o n\xf3i|b\xe1o vi\u1ebft|b\xe1o \u0111\u01b0a tin|b\xe1o ch\xed|b\xe0i b\xe1o|tin h\xf4m nay|tin l\xfd s\u01a1n|tin v\u1ec1|\u0111\u1ecdc tin|c\u1eadp nh\u1eadt g\xec m\u1edbi",!0)!=null||a6.W("news|what s new|whats new|what is new|latest|headlines|any updates",!0)!=null)s=!(a6.Y("t\xe0u|ca n\xf4|l\u1ecbch t\xe0u|c\u1ea3ng|app|\u1ee9ng d\u1ee5ng|tin nh\u1eafn|nh\u1eafn tin|wifi|th\xf4ng b\xe1o",!0)!=null||a6.W("ferry|ferries|boat|app|port|learn",!0)!=null)
else s=!1
w=s?6:7
break
case 6:a3=C
a4=a6
w=8
return A.l(t.vL(),$async$j2)
case 8:u=a3.bSP(a4,a8,t.d.$0())
w=1
break
case 7:s=t.d
r=s.$0()
a3=C
a4=a6
a5=r
w=a6.Y("s\u1ef1 ki\u1ec7n|s\u1eafp t\u1edbi|ho\u1ea1t \u0111\u1ed9ng",!0)!=null||a6.W("event|events|upcoming",!0)!=null?9:11
break
case 9:w=12
return A.l(t.vL(),$async$j2)
case 12:w=10
break
case 11:a8=B.ok
case 10:p=a3.bQG(a4,a5,a8)
if(p!=null){u=p
w=1
break}o=C.bTH(a6,s.$0())
if(o!=null){u=o
w=1
break}n=C.bmF(D.c.L(a6.b," "),s.$0(),t.r)
if(n!=null){if(n.c==="/trip/edit?interest=family"){s=C.wI(a6)
m=s==null?null:s.a}else m=null
if(m==null||m.ay||m.c!=null||m.e==="/sights"){u=n
w=1
break}}l=C.biF(a6)
k=C.aha(a6)
s=A.a([],x.i)
for(r=C.w_(a6),j=r.length,i=0;i<r.length;r.length===j||(0,A.z)(r),++i){h=r[i]
if(h.a==="sight_cang")g=a6.Y("sa k\u1ef3|chu lai|\u0111\xe0 n\u1eb5ng|h\u1ed9i an|s\xe2n bay|qu\u1ea3ng ng\xe3i",!0)!=null||a6.W("sa ky|chu lai|da nang|hoi an|airport|quang ngai",!0)!=null
else g=!1
if(!g)s.push(h)}if(s.length>1)r=(k==null?null:k.a)===B.i9||a6.Y("t\u1eeb|c\xe1ch|g\u1ea7n h\u01a1n",!0)!=null||a6.W("from|between",!0)!=null
else r=!1
if(r){u=C.bm9(s[0],s[1])
w=1
break}f=C.H5(a6)
if(f!=null){u=C.bT8(f,a6)
w=1
break}if(s.length!==0)e=null
else if(l===B.kU){r=t.r.r
if(r==null)r=t.w
e=r}else{r=l===B.kV?t.w:null
e=r}d=C.wI(a6)
a0=A.cy(new A.C(s,new C.akJ(l,k),x.au))
if(a0!=null){s=a0.e
r=k==null
j=r?0:k.b+6
if(d==null||d.b<=s+6+j||d.a.c===B.er){s=a0.b
if(s!=null)s=C.byc(s,r?null:k.a)
else{if((r?null:k.a)!==B.ml)s=(r?null:k.a)===B.i9
else s=!0
s=s?C.byu(a0):C.bxY(a0)}u=s
w=1
break}}if(d==null){u=null
w=1
break}if(l!=null&&d.a.c===B.er){u=C.VZ(l.b,a6,e)
w=1
break}s=d.a
a1=C.bD2(s.c)
w=13
return A.l(t.z3(s,a6,e),$async$j2)
case 13:a2=a8
u=a2.r==null&&a1!=null?a2.aOi(a1):a2
w=1
break
case 1:return A.u(u,v)}})
return A.v($async$j2,v)},
rJ(){var w=0,v=A.w(x.bd),u,t=2,s,r=this,q,p,o
var $async$rJ=A.x(function(d,e){if(d===1){s=e
w=t}while(true)switch(w){case 0:t=4
w=7
return A.l(r.a.$0(),$async$rJ)
case 7:q=e
u=q
w=1
break
t=2
w=6
break
case 4:t=3
o=s
u=null
w=1
break
w=6
break
case 3:w=2
break
case 6:case 1:return A.u(u,v)
case 2:return A.t(s,v)}})
return A.v($async$rJ,v)},
t3(){var w=0,v=A.w(x.h),u,t=2,s,r=this,q,p,o
var $async$t3=A.x(function(d,e){if(d===1){s=e
w=t}while(true)switch(w){case 0:t=4
w=7
return A.l(r.b.$0(),$async$t3)
case 7:q=e
u=q
w=1
break
t=2
w=6
break
case 4:t=3
o=s
u=null
w=1
break
w=6
break
case 3:w=2
break
case 6:case 1:return A.u(u,v)
case 2:return A.t(s,v)}})
return A.v($async$t3,v)},
vL(){var w=0,v=A.w(x.z),u,t=2,s,r=this,q,p,o
var $async$vL=A.x(function(d,e){if(d===1){s=e
w=t}while(true)switch(w){case 0:t=4
w=7
return A.l(r.c.$0(),$async$vL)
case 7:q=e
u=q
w=1
break
t=2
w=6
break
case 4:t=3
o=s
u=B.ok
w=1
break
w=6
break
case 3:w=2
break
case 6:case 1:return A.u(u,v)
case 2:return A.t(s,v)}})
return A.v($async$vL,v)},
z3(d,e,f){return this.apd(d,e,f)},
apd(d,e,f){var w=0,v=A.w(x.D),u,t=this,s,r,q,p,o,n,m,l,k
var $async$z3=A.x(function(g,h){if(g===1)return A.t(h,v)
while(true)switch(w){case 0:n=d.Q
if(n!=null){u=n.$1(e)
w=1
break}s=d.c
if(s==null){r=d.b
q=d.r
p=q.a
o=$.d()
if(o.a===D.b)r=p
p=d.ax
p=p==null?null:p.$0()
if(p==null)p=B.a1
q=o.a===D.b?q.b:d.f
u=new C.bF(r,d.at,d.e,D.p,p,q,null,null,null)
w=1
break}w=B.ou===s?3:4
break
case 3:m=C
l=d.as
k=e
w=5
return A.l(t.rJ(),$async$z3)
case 5:u=m.bx3(l,k,h,t.d.$0())
w=1
break
case 4:w=B.Cx===s?6:7
break
case 6:m=C
w=8
return A.l(t.t3(),$async$z3)
case 8:u=m.bhV(h,e,t.d.$0())
w=1
break
case 7:if(B.kU===s||B.kV===s||B.ow===s||B.ov===s){u=C.VZ(s.b,e,f)
w=1
break}if(B.ox===s){u=C.ahg(e,D.p)
w=1
break}if(B.er===s){r=d.d
r.toString
r=A.dA(r)
r.toString
u=C.byc(r,null)
w=1
break}case 1:return A.u(u,v)}})
return A.v($async$z3,v)},
A7(d,e,f){return this.aBK(d,e,f)},
aBK(b2,b3,b4){var w=0,v=A.w(x.Z),u,t=this,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1
var $async$A7=A.x(function(b5,b6){if(b5===1)return A.t(b6,v)
while(true)switch(w){case 0:b1=b3.a
if(C.boC(b2)){u=null
w=1
break}s=b1.length===1?D.c.gbS(b1):null
if(b1.length===0){r=C.ahq(b2)
q=r.b
if(q!==r.a){p=b2.b
o=p.length
if(o<=7){n=!0
if(o>3){o=$.bmZ()
m=D.c.L(p," ")
if(!o.b.test(m)){o=$.bmY()
p=D.c.L(p," ")
p=o.b.test(p)}else p=n}else p=n
n=p}else n=!1}else n=!1
l=new C.akE(t)
k=t.x.length>1||l.$1(B.eY)||l.$1(B.eX)
if(n&&l.$1(B.fu))t.r=t.r.bu(new C.mF(null,null,null,!1,!1,null,q,null))
if(!b4.gJX())p=n&&k
else p=!0
if(p&&D.c.co(b3.b,new C.akB(n))&&b2.b.length<=12){if(t.x.length===0){if(b4.gJX())q=!(b2.Y(y.Z,!0)!=null||b2.W(y.N,!0)!=null||C.bwy(b2))
else q=!1
if(q){q="M\xecnh ghi nh\u1edb r\u1ed3i: "+D.c.L(t.r.gJn(),", ")+".\n\nB\u1ea1n mu\u1ed1n bi\u1ebft g\xec tr\u01b0\u1edbc: t\xe0u, ch\u1ed7 ng\u1ee7, hay \u0111\u1ec3 app x\u1ebfp l\u1ecbch lu\xf4n?"
p="Got it: "+D.c.L(t.r.gJn(),", ")+".\n\nWhat would you like first: ferries, a place to sleep, or a full plan?"
o=$.d()
if(o.a===D.b)q=p
p=t.r.gxP()
m=A.a([C.H3("stay",t.r.r),"/booking?seg=tau"],x.s)
o=o.a===D.b
j=o?B.anT:B.aiM
q=new C.bF(q,null,p,m,B.a1,j,o?"itinerary":"l\u1ecbch tr\xecnh",null,null)}else q=null
u=q
w=1
break}p=A.a([],x.O)
for(o=t.x,m=o.length,j=!q,i=0;i<o.length;o.length===m||(0,A.z)(o),++i){h=o[i]
if(!(n&&h.a===B.bV&&j))p.push(n?h.aOx(q):h)}if(n&&D.c.b7(p,new C.akC()))t.r=t.r.bu(new C.mF(null,null,null,!1,!1,null,q,null))
u=t.arR(b2,p,!0)
w=1
break}u=null
w=1
break}g=A.a([],x.C)
q=b1.length
p=b3.b
o=p.length
w=q+o>1?3:4
break
case 3:q=x.s,m=t.d,i=0
case 5:if(!(i<p.length)){w=7
break}j=p[i]
f=j.b
e=!0
if(g.length<2)if(C.boz(f)){if(!(f.Y(y.Z,!0)!=null||f.W(y.N,!0)!=null))if(f.Y(y.E,!0)!=null||f.W(y.I,!0)!=null){e=$.Ws()
d=A.fg(D.c.L(f.b," "))
if(e.b.test(" "+d+" "))e=!(f.Y("gi\xe1|gi\xe1 v\xe9|bao nhi\xeau ti\u1ec1n",!0)!=null||f.W("price|cost|fare",!0)!=null)
else e=!1
e=!e}else e=!1
else e=!0
if(!e){e=C.bkS(f,m.$0())
e=e.a!=null||e.b!=null||e.c!=null}else e=!1}if(e){w=6
break}e=A.hR(g)
e=e==null?null:e.b.r
d=A.hR(g)
a0=t.FX(f,e,d==null?null:d.b.w)
w=a0==null?8:10
break
case 8:b6=null
w=9
break
case 10:w=11
return A.l(t.j2(C.dU(a0)),$async$A7)
case 11:case 9:a1=b6
w=a1==null?12:13
break
case 12:w=14
return A.l(t.j2(f),$async$A7)
case 14:a1=b6
case 13:if(a1==null||a1.a.length===0){w=6
break}if(D.c.b7(b1,new C.akD())&&a1.r==="\u0110\u1ea3o B\xe9"&&C.aha(f)==null){w=6
break}e=a1.r
if(e!=null)d=C.w_(C.dU(e)).length!==0||C.H5(C.dU(e))!=null
else d=!1
if(d){e.toString
d=e}else d=D.d.ak(f.a)
d=d.length===0?d:d[0].toUpperCase()+D.d.bT(d,1)
a2=C.biE(a1.a)
a3=A.a([],q)
a4=a1.c
if(a4!=null)a3.push(a4)
a4=J.w7(a1.e,1).cq(0)
a5=a1.b
a6=a1.w
a7=a1.f
a8=A.J(a7)
a9=new A.eF(a7,0,1,a8.i("eF<1>"))
a9.ka(a7,0,1,a8.c)
g.push(new A.abz(j.a,new C.hX(!0,d,a2,a3,a4,a5,e,a6,a9.cq(0))))
case 6:p.length===o||(0,A.z)(p),++i
w=5
break
case 7:case 4:if(s!=null&&g.length===0){b0=s.a
if(B.bV===b0){q=!0
if(!s.c)if(!(b2.Y(y.g,!0)!=null||b2.W(y.y,!0)!=null)){p=C.wI(b2)
if((p==null?null:p.a.c)==null){q=C.wI(b2)
q=(q==null?null:q.a.Q)!=null}}}else q=!1
if(q){t.x=b1
a1=C.bcV(s.c)
if(t.r.gJX()){q=A.W(a1.d,!0,x.N)
q.push("/trip/edit")
q=a1.aOu(q)}else q=a1
u=q
w=1
break}if(B.eY===b0){q=t.r
q=q.a!=null||q.b!=null||b2.Y("c\u1ea3 chuy\u1ebfn|chuy\u1ebfn \u0111i|t\u1ed5ng c\u1ed9ng|t\u1ed5ng chi ph\xed",!0)!=null||b2.W("in total|total cost|whole trip|altogether",!0)!=null}else q=!1
if(q){u=t.O2(b2,b1)
w=1
break}if(B.fu===b0&&b4.gJX()&&C.ahu(b2.a)==null){u=t.O2(b2,b1)
w=1
break}t.x=b1
u=null
w=1
break}u=b1.length+g.length<2?null:t.arS(b2,b1,g)
w=1
break
case 1:return A.u(u,v)}})
return A.v($async$A7,v)},
rC(d,e,f,g){return this.arT(d,e,f,g)},
O2(d,e){return this.rC(d,e,!1,B.Ca)},
arR(d,e,f){return this.rC(d,e,f,B.Ca)},
arS(d,e,f){return this.rC(d,e,!1,f)},
arT(d,e,f,g){var w=0,v=A.w(x.D),u,t=this,s,r,q,p,o,n
var $async$rC=A.x(function(h,i){if(h===1)return A.t(i,v)
while(true)switch(w){case 0:n=A.aA(x.Q)
for(s=e.length,r=0;r<e.length;e.length===s||(0,A.z)(e),++r)n.H(0,e[r].a)
w=n.n(0,B.j3)?3:5
break
case 3:w=6
return A.l(t.t3(),$async$rC)
case 6:w=4
break
case 5:i=null
case 4:q=i
w=n.n(0,B.cu)||n.n(0,B.eY)||n.n(0,B.bV)?7:9
break
case 7:w=10
return A.l(t.rJ(),$async$rC)
case 10:w=8
break
case 9:i=null
case 8:p=i
o=C.bQS(e,t.r,new A.abV(p,t.d.$0(),q),g)
if(!f)t.x=e
u=n.n(0,B.bV)&&!n.n(0,B.cu)?t.a_i(o,p):o
w=1
break
case 1:return A.u(u,v)}})
return A.v($async$rC,v)},
aK3(d){var w=y.g,v=y.y,u=C.H5(d),t=$.byD(),s=d.b,r=D.c.L(s," ")
if(!t.b.test(r)||D.c.b7(C.w_(d),new C.akI()))return d
r=!1
if(u==null){if(this.w===!0){r=this.e
r=C.w_(C.dU(r==null?"":r)).length===0}}else if(A.n0(u))r=d.Y(w,!0)!=null||d.W(v,!0)!=null
if(!r)return d
if(d.Y("\u1edf \u0111\xf3|t\u1edbi \u0111\xf3|\u0111\u1ebfn \u0111\xf3|ra \u0111\xf3|qua \u0111\xf3|sang \u0111\xf3|ch\u1ed7 \u0111\xf3|n\u01a1i \u0111\xf3|b\xean \u0111\xf3|ngo\xe0i \u0111\xf3",!1)==null){r=$.byB()
s=D.c.L(s," ")
s=!r.b.test(s)}else s=!1
if(s)return d
t=A.a7(t.a,!1,!1,!1)
if(d.Y(w,!0)!=null||d.W(v,!0)!=null)s=$.d().a===D.b?"to dao be":"sang \u0111\u1ea3o b\xe9"
else s=$.d().a===D.b?"on dao be":"\u1edf \u0111\u1ea3o b\xe9"
return C.dU(D.d.ff(d.a,t,s))},
z6(d){return this.apC(d)},
apC(a1){var w=0,v=A.w(x.Z),u,t=this,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0
var $async$z6=A.x(function(a2,a3){if(a2===1)return A.t(a3,v)
while(true)switch(w){case 0:a0=A.a([],x.t)
for(s=D.d.iY(a1.a,$.byC()),r=s.length,q=0;q<s.length;s.length===r||(0,A.z)(s),++q){p=s[q]
if(D.d.ak(p).length!==0)a0.push(C.dU(p))}s=a0.length
if(s<2||s>3||C.bmF(D.c.L(a1.b," "),t.d.$0(),B.P3)!=null){u=null
w=1
break}if(C.boC(a1)){u=null
w=1
break}o=A.a([],x.af)
s=a0.length,q=0
case 3:if(!(q<a0.length)){w=5
break}p=a0[q]
if(p.b.length<2){u=null
w=1
break}if(o.length!==0){r=C.wI(p)
r=(r==null?null:r.a.ay)===!0&&t.FX(p,D.c.gZ(o).r,D.c.gZ(o).w)==null}else r=!1
if(r){w=4
break}n=A.hR(o)
r=n==null
m=r?null:n.r
l=t.FX(p,m,r?null:n.w)
w=l==null?6:8
break
case 6:a3=null
w=7
break
case 8:w=9
return A.l(t.j2(C.dU(l)),$async$z6)
case 9:case 7:k=a3
w=k==null?10:11
break
case 10:w=12
return A.l(t.j2(p),$async$z6)
case 12:k=a3
case 11:if(k==null){w=4
break}if(D.c.co(o,new C.akA(k)))o.push(k)
case 4:a0.length===s||(0,A.z)(a0),++q
w=3
break
case 5:if(o.length<2){u=null
w=1
break}j=o[0]
i=o[1]
a0=x.N
s=A.aA(a0)
for(r=x.S,m=A.ca(o,0,A.cP(2,"count",r),x.D),h=m.$ti,m=new A.bI(m,m.gF(0),h.i("bI<az.E>")),h=h.i("az.E");m.q();){g=m.d
g=(g==null?h.a(g):g).b
if(g!=null)s.H(0,g)}m=C.biE(j.a)
h=C.biE(i.a)
s=s.a===0?null:s.L(0," ")
g=j.c
f=A.aA(a0)
e=i.c
if(e!=null)f.H(0,e)
f.u(0,j.d)
f=A.vd(f,2,f.$ti.c)
f=A.W(f,!0,A.y(f).i("E.E"))
e=J.w7(j.e,1).cq(0)
d=i.f
a0=A.dv(A.ca(d,0,A.cP(2,"count",r),A.J(d).c),a0)
d=j.f
a0.u(0,A.ca(d,0,A.cP(2,"count",r),A.J(d).c))
u=new C.bF(m+"\n\n"+h,s,g,f,e,A.W(a0,!0,A.y(a0).c),i.r,i.w,null)
w=1
break
case 1:return A.u(u,v)}})
return A.v($async$z6,v)},
FX(d,e,f){var w,v,u,t,s,r,q,p,o,n=null
if(e==null||d.b.length>9)return n
w=d.b
v=D.c.L(w," ")
u=$.bmZ()
t=u.b.test(v)
s=$.bn_()
r=s.b.test(v)&&d.W("is there|are there|there is|there are|is it",!0)==null
q=C.w_(d).length!==0||C.H5(d)!=null
p=t?D.d.ff(D.d.ff(v,u,""),$.bmY(),""):v
if(q){if(r)w=d.Y("t\u1eeb|c\xe1ch",!0)!=null||d.W("from",!0)!=null
else w=!1
if(w)return D.d.ff(v,s,e)
if(!t)return n
if(C.ahp(d)!=null&&C.biF(C.dU(e))!=null)return A.j(e)+" "+p
return f==null||C.aha(d)!=null?n:p+" "+A.j(f)}if(r)return A.j(e)+" "+D.d.ak(A.bv(p,s," "))
if(C.biF(d)!=null){if(C.ahp(C.dU(e))===!0&&C.ahp(d)==null&&d.Y("l\xfd s\u01a1n",!1)==null&&w.length<=7){w=$.d().a===D.b?"dao be":"\u0111\u1ea3o b\xe9"
w=p+" "+w}else w=n
return w}w=C.wI(d)
o=w==null?n:w.a
if(t)w=o==null||o.ay
else w=!1
if(w)return A.j(e)+" "+p
if(C.aha(d)!=null||C.GZ(d,this.d.$0())!=null||C.bm8(d)!=null||d.Y("s\u1ed1 \u0111i\u1ec7n tho\u1ea1i|\u0111i\u1ec7n tho\u1ea1i|r\u1ebb nh\u1ea5t|r\u1ebb h\u01a1n|g\u1ea7n nh\u1ea5t|c\xf3 gi\xe1",!0)!=null||d.W("phone|phone number|cheaper|cheapest|price",!0)!=null)w=o==null||o.ay
else w=!1
return w?A.j(e)+" "+p:n}}
C.Ia.prototype={
l(){$.d().I(this.ga3B())
if(this===$.akL)$.akL=null
this.cZ()},
Iy(d){return this.aN9(d)},
aN9(d){var w=0,v=A.w(x.H),u,t=this,s,r,q,p,o,n,m
var $async$Iy=A.x(function(e,f){if(e===1)return A.t(f,v)
while(true)switch(w){case 0:m=D.d.ak(d)
if(m.length===0||t.e){w=1
break}s=t.d
s.push(C.bD0(m))
t.e=!0
t.f=D.p
t.T()
r=t.w
q=t.b
q===$&&A.b()
w=3
return A.l(q.uH(m),$async$Iy)
case 3:p=f
if(r!==t.w){w=1
break}o=p.r
if(o!=null){q=o!==($.d().a===D.b)
n=o}else{n=null
q=!1}if(q){t.e=!1
A.aiW(n)
w=1
break}s.push(p)
t.e=!1
t.f=C.boJ(m,p)
t.T()
case 1:return A.u(u,v)}})
return A.v($async$Iy,v)},
ac(d){var w,v,u=this,t=u.d,s=A.W(t,!0,x.y),r=u.b
r===$&&A.b()
w=u.f
v=u.c
v===$&&A.b();++u.w
u.b=u.a.$0()
D.c.ac(t)
u.e=u.r=!1
u.f=null
u.T()
return new C.akM(u,s,u.w,v,r,w)},
Gx(){var w=0,v=A.w(x.H),u,t=this,s,r,q,p,o,n,m,l,k,j
var $async$Gx=A.x(function(d,e){if(d===1)return A.t(e,v)
while(true)switch(w){case 0:k=$.d().a===D.b
j=t.c
j===$&&A.b()
if(k===j){w=1
break}t.c=k
k=A.a([],x.s)
for(j=t.d,s=j.length,r=0;r<j.length;j.length===s||(0,A.z)(j),++r){q=j[r]
if(q.c)k.push(q.a)}s=++t.w
t.b=t.a.$0()
p=k.length===0
t.f=p?null:D.p
t.e=t.r=!p
t.T()
if(k.length===0){w=1
break}p=x._
o=A.a([],p)
n=k.length,r=0
case 3:if(!(r<k.length)){w=5
break}m=k[r]
w=6
return A.l(t.b.uH(m),$async$Gx)
case 6:l=e
if(s!==t.w){w=1
break}D.c.u(o,A.a([new C.q2(m,null,!0,D.p,B.a1,D.p,null),l],p))
case 4:k.length===n||(0,A.z)(k),++r
w=3
break
case 5:D.c.ac(j)
D.c.u(j,o)
t.e=!1
t.f=C.boJ(D.c.gZ(k),D.c.gZ(o))
t.T()
t.r=!1
case 1:return A.u(u,v)}})
return A.v($async$Gx,v)}}
C.mF.prototype={
gJX(){return this.a!=null||this.b!=null||this.c!=null},
bu(d){var w,v,u,t,s,r,q,p,o,n=this,m=d.a
if(m==null)m=n.a
w=d.b
if(w==null)w=n.b
v=d.c
if(v==null)v=n.c
u=d.d||n.d
t=d.e||n.e
s=d.f
if(s==null)s=n.f
r=d.r
q=r==null
p=q?n.r:r
o=d.w
if(o==null)r=!q&&r!==n.r?null:n.w
else r=o
return new C.mF(m,w,v,u,t,s,p,r)},
agd(){var w=this
return new C.mF(w.a,w.b,w.c,w.d,w.e,null,w.r,w.w)},
gF(d){var w,v,u,t=this.a
if(t==null)t=null
else{w=t-1
if(w===0)t=$.d().a===D.b?"a day trip":"\u0111i trong ng\xe0y"
else{t=A.j(t)
v=t+" ng\xe0y "+w+" \u0111\xeam"
u=w===1?"night":"nights"
u=t+" days, "+w+" "+u
t=$.d().a===D.b?u:v}}return t},
gJn(){var w,v,u,t,s,r,q=this,p=A.a([],x.s),o=q.gF(0)
if(o!=null)p.push(o)
w=q.r
if(w!=null){if(w)v=$.d().a===D.b?"sleeping on \u0110\u1ea3o B\xe9":"ng\u1ee7 \u1edf \u0110\u1ea3o B\xe9"
else v=$.d().a===D.b?"sleeping on the main island":"ng\u1ee7 \u1edf \u0110\u1ea3o L\u1edbn"
p.push(v)}u=q.b
if(u!=null){v=A.j(u)
t=v+" ng\u01b0\u1eddi"
s=u===1?"person":"people"
s=v+" "+s
p.push($.d().a===D.b?s:t)}if(q.e)p.push($.d().a===D.b?"with children":"c\xf3 tr\u1ebb nh\u1ecf")
r=q.c
if(r!=null){v="ng\xe2n s\xe1ch "+A.aY(r)
t=A.aY(r)+" budget"
p.push($.d().a===D.b?t:v)}return p},
gxP(){var w,v,u,t,s,r=this,q=null,p=x.N
p=A.F(p,p)
w=r.a
if(w==null)w=r.d?2:q
if(w!=null)p.p(0,"days",A.j(D.h.cd(w,1,5)))
v=r.b
if(v!=null)p.p(0,"people",A.j(D.h.cd(v,1,20)))
u=r.c
if(u!=null)p.p(0,"budget",A.j(u))
if(r.e)p.p(0,"interest","family")
t=r.f
if(t!=null)p.p(0,"date",""+A.ao(t)+"-"+D.d.bd(""+A.a1(t),2,"0")+"-"+D.d.bd(""+A.ab(t),2,"0"))
s=r.w
if(s!=null)p.p(0,"stay",s)
else if(r.r===!0)p.p(0,"stay","small")
return A.mS(q,q,"/trip/edit",q,q,p.a===0?q:p,q,q).gmI()}}
C.f7.prototype={
K(){return"Need."+this.b}}
C.lR.prototype={
aVs(d){var w=this
return new C.lR(w.a,C.dU(w.b.a+", "+d.a),w.c,w.d,w.e,w.f)},
IW(d,e,f,g){var w=this,v=e==null?w.c:e,u=d==null?w.d:d,t=g==null?w.e:g,s=f==null?w.f:f
return new C.lR(w.a,w.b,v,u,t,s)},
aOx(d){return this.IW(null,null,d,null)},
aOI(d,e){return this.IW(d,null,null,e)},
Ta(d,e){return this.IW(d,e,null,null)},
aP_(d,e,f){return this.IW(d,e,f,null)}}
C.nC.prototype={
gyb(){var w,v=this,u=v.d
if(u===$){w=A.cU(v.b,0,x.N).b7(0,new C.aB9(v))
v.d!==$&&A.ag()
u=v.d=!w}return u},
gF(d){return this.b.length},
Uu(a1,a2,a3){var w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0
for(w=C.bPi(a1),v=w.length,u=this.b,t=!a3,s=this.c,r=null,q=0;q<w.length;w.length===v||(0,A.z)(w),++q){p=w[q]
if(r!=null&&p.a<=r.c)continue
o=p.c
n=J.bm(o)
m=n.gF(o)
l=m===1
for(k=p.b,j=J.bm(k),i=0;i+m<=u.length;++i){h=!0
g=0
while(!0){if(!(h&&g<m))break
f=i+g
e=u[f]
if(a2){f=l?e:s[f]
h=f===j.h(k,g)}else if(e!==n.h(o,g)){h=!1
if(e===j.h(k,g))if(l){if(this.gyb())if($.d().a!==D.b)f=!t||!B.aU1.n(0,n.h(o,g))
else f=h
else f=h
h=f}else h=!0}++g}if(h&&l){f=i+1
d=f<u.length?u[i]+" "+u[f]:""
a0=i>0?u[i-1]+" "+u[i]:""
f=$.bAV()
if(!f.b.test(d)){f=$.bAW()
h=!f.b.test(a0)}else h=!1}if(h){r=new A.abS(i,m,p.a)
break}}}return r},
Y(d,e){return this.Uu(d,!1,e)},
W(d,e){return this.Uu(d,e,!1)}}
C.wH.prototype={
O(){var w=null
return new C.Pw(new A.cE(D.bs,$.aa()),A.v0(0,w,w),A.jD(!0,w,!0,!0,w,w,!1),new A.bf(w,x.cl))}}
C.Pw.prototype={
ghK(){var w,v,u,t=this,s=t.r
if(s===$){t.a.toString
w=$.akL
if(w==null){w=A.a([],x._)
w=new C.Ia(C.bwG(),w,$.aa())
w.b=C.bwG().$0()
v=$.d()
w.c=v.a===D.b
v.M(w.ga3B())
$.akL=w
u=w}else u=w
t.r!==$&&A.ag()
s=t.r=u}return s},
gOn(){var w=this.ghK().f
if(w==null)w=$.d().a===D.b?B.aq5:B.ad9
return w},
a1(){var w=this
w.af()
w.ghK().M(w.ga_I())
if(w.ghK().d.length!==0)w.a6y(!0)},
ar1(){var w=this
if(w.c==null)return
w.A(new C.aQ6())
if(w.ghK().r)return
if(w.ghK().e||w.ghK().d.length===0)w.a5V()
else w.aIK()},
l(){var w,v=this
v.ghK().I(v.ga_I())
w=v.d
w.P$=$.aa()
w.y2$=0
v.e.l()
v.f.l()
v.ab()},
R6(d){if(D.d.ak(d).length===0||this.ghK().e)return
this.d.eX(D.f4)
this.ghK().Iy(d)},
aCE(){var w,v,u=null,t=this.ghK().ac(0),s=this.c.a6(x.cB).f
s.CM()
w=$.d().a===D.b
v=A.f(w?"Chat cleared":"\u0110\xe3 xo\xe1 cu\u1ed9c tr\xf2 chuy\u1ec7n",u,u,u,u,u,u,u,u)
s.dg(A.ev(A.ND(w?"Undo":"L\u1ea5y l\u1ea1i",t),u,u,u,u,D.r,u,v,u,D.aF,u,u,u,u,u,u,u,u,u))},
a6y(d){$.am.dx$.push(new C.aQ8(this,d))},
aIK(){return this.a6y(!1)},
a5V(){$.am.dx$.push(new C.aQ7(this))},
t(d){var w,v,u,t,s,r,q,p,o,n,m,l=this,k=null,j=A.ac(d).c
j===$&&A.b()
if(j.eE()){j=$.d()
w=j.a===D.b?"Back":"Quay l\u1ea1i"
v=w
w=j
j=v}else{j=$.d()
w=j.a===D.b?"Go to Home":"V\u1ec1 Trang ch\u1ee7"
v=w
w=j
j=v}u=A.ac(d).c
u===$&&A.b()
j=A.e7(k,k,k,A.aQ(u.eE()?D.ks:D.iH,k,k,k),k,k,new C.aQa(d),k,k,k,j)
u=A.f(w.a===D.b?"L\xfd S\u01a1n assistant":"Tr\u1ee3 l\xfd L\xfd S\u01a1n",1,D.bf,k,k,D.b1,k,k,k)
if(l.ghK().e)t=w.a===D.b?"Typing...":"\u0110ang tr\u1ea3 l\u1eddi..."
else t=w.a===D.b?"L\xfd S\u01a1n Go automated assistant":"Tr\u1ee3 l\xfd t\u1ef1 \u0111\u1ed9ng c\u1ee7a L\xfd S\u01a1n Go"
s=x.p
t=A.a4(A.a([B.QT,D.aJ,new A.ee(1,D.bh,A.a_(A.a([u,A.m3(D.E,A.f(t,k,k,k,k,A.aL(k,k,l.ghK().e?D.cT:D.x,k,k,k,k,k,k,k,k,12.5,k,k,k,k,k,!0,k,k,k,k,k,k,k,k),k,k,k),D.c1)],s),D.q,D.f,D.i,0),k)],s),D.n,D.f,D.i,0)
u=A.a([B.a6E],s)
if(l.ghK().d.length!==0){w=w.a===D.b?"New chat, clears this conversation":"Tr\xf2 chuy\u1ec7n m\u1edbi, xo\xe1 n\u1ed9i dung hi\u1ec7n t\u1ea1i"
u.push(A.e7(k,k,k,B.a4T,k,k,l.gaCD(),k,k,k,w))}else u.push(D.au)
j=A.d3(u,k,!0,k,k,1,k,k,k,!1,k,!1,k,k,j,k,!0,k,k,k,k,k,t,k,k,k,1,k)
w=A.a([],s)
if(l.ghK().d.length===0)w.push(l.aqC())
for(u=A.cU(l.ghK().d,0,x.y),t=J.ai(u.a),u=u.b,r=new A.cC(t,u),q=l.w;r.q();){p=r.c
p=p>=0?new A.c(u+p,t.gE()):A.a2(A.b5())
o=p.b
if(o.c){p=p.a===D.c.Ke(l.ghK().d,new C.aQb())?q:k
n=o.b
m=o.a
n=n==null?m:m+"\n\n"+n
m=A.a7("^# ",!0,!0,!1)
p=new A.P(B.a_q,new A.dc(D.i6,k,k,A.a8(k,A.f(A.bv(n,m,""),k,k,k,k,B.b3v,k,k,k),D.l,k,k,B.SZ,k,k,k,k,D.n8,k,k,k),k),p)}else p=new C.a2i(o,k)
w.push(p)}if(l.ghK().e)w.push(new A.P(D.df,A.a4(A.a([B.xg,D.au,A.a8(k,B.bdM,D.l,k,k,new A.as(D.j,k,A.dP(D.bE,1),B.xp,k,k,D.w),k,k,k,k,D.rO,k,k,k)],s),D.n,D.f,D.i,0),k))
w=A.a([A.av(A.eO(A.a_(w,D.G,D.f,D.i,0),D.r,l.e,B.ZS,D.ae),1)],s)
if(l.ghK().d.length!==0&&l.gOn().length!==0)w.push(l.aqt())
w.push(l.aq4())
return A.cD(j,D.c9,A.a_(w,D.n,D.f,D.i,0),k,!1,k,k,k)},
aqC(){var w,v,u,t,s,r=null,q=$.d().a===D.b,p=A.f(q?"L\xfd S\u01a1n assistant":"Tr\u1ee3 l\xfd L\xfd S\u01a1n",r,r,r,r,D.d6,r,r,r)
q=q?"Ask me about your trip to L\xfd S\u01a1n: ferries, stays, food, sights, weather, emergency numbers.":"H\u1ecfi m\xecnh v\u1ec1 chuy\u1ebfn \u0111i L\xfd S\u01a1n: l\u1ecbch t\xe0u, ch\u1ed7 \u1edf, \u0103n u\u1ed1ng, \u0111i\u1ec3m \u0111\u1ebfn, th\u1eddi ti\u1ebft, s\u1ed1 kh\u1ea9n c\u1ea5p."
q=A.f(q,r,r,r,r,A.aL(r,r,D.x,r,r,r,r,r,r,r,r,14,r,r,r,r,1.5,!0,r,r,r,r,r,r,r,r),D.aP,r,r)
w=x.p
v=A.a([],w)
for(u=this.gOn(),t=u.length,s=0;s<u.length;u.length===t||(0,A.z)(u),++s)v.push(this.a6Y(u[s]))
v=A.cO(D.Pg,v,D.am,8,8)
u=A.aT(14)
t=A.aQ(D.iG,D.m,r,18)
return A.a_(A.a([D.bp,B.QU,D.aw,p,D.av,q,D.aX,v,D.bp,A.a8(r,A.a4(A.a([t,D.aJ,A.av(A.f($.d().a===D.b?"These are automatic answers from the data in the app, not from a real person. Your questions stay on this device.\n\nFerry times come from Sa K\u1ef3 port, please check with the port before you travel.":"\u0110\xe2y l\xe0 tr\u1ea3 l\u1eddi t\u1ef1 \u0111\u1ed9ng t\u1eeb d\u1eef li\u1ec7u trong app, kh\xf4ng ph\u1ea3i ng\u01b0\u1eddi th\u1eadt. C\xe2u b\u1ea1n h\u1ecfi ch\u1ec9 x\u1eed l\xfd tr\xean m\xe1y n\xe0y, kh\xf4ng g\u1eedi \u0111i.\n\nL\u1ecbch t\xe0u l\u1ea5y t\u1eeb c\u1ea3ng Sa K\u1ef3, c\u1ea7n ki\u1ec3m tra l\u1ea1i v\u1edbi c\u1ea3ng tr\u01b0\u1edbc khi \u0111i.",r,r,r,r,E.OE,r,r,r),1)],w),D.n,D.f,D.i,0),D.l,r,r,new A.as(D.F,r,r,u,r,r,D.w),r,r,r,r,D.bQ,r,r,r),D.bp],w),D.n,D.f,D.i,0)},
aqt(){var w,v,u,t=null,s=A.a([],x.p)
for(w=this.gOn(),v=w.length,u=0;u<w.length;w.length===v||(0,A.z)(w),++u)s.push(this.a6Y(w[u]))
return A.a8(t,A.eO(A.a4(s,D.n,D.f,D.i,8),D.r,t,D.dh,D.bo),D.l,t,t,t,t,t,t,t,D.iw,t,t,1/0)},
a6Y(d){var w=null,v=A.dP(D.bE,1),u=A.aT(20)
return new A.b9(new C.aQ9(this,d),A.a8(w,A.cS(A.f(d,w,w,w,w,D.lR,w,w,w),1,1),D.l,w,D.ie,new A.as(D.j,w,v,u,w,w,D.w),w,w,w,w,E.zm,w,w,w),w,w,w)},
aq4(){var w,v,u=this,t=null,s=u.c
s.toString
s=A.be(s,t,x.cz).w
w=$.d()
v=w.a===D.b?"Ask about L\xfd S\u01a1n\u2026":"H\u1ecfi g\xec v\u1ec1 L\xfd S\u01a1n\u2026"
v=A.av(A.dN(!0,D.p,!1,t,!0,D.r,t,A.dW(),u.d,t,t,t,t,t,2,A.fT(t,t,t,D.n8,t,t,t,t,!0,t,t,t,t,t,t,D.c9,!0,t,t,t,t,t,t,t,t,t,t,t,t,A.aL(t,t,D.x,t,t,t,t,t,t,t,t,15,t,t,t,t,t,!0,t,t,t,t,t,t,t,t),v,t,t,t,t,t,t,t,t,t,!0,t,t,t,t,t,t,t,t,t,t,t,t,t),D.P,!0,t,!0,t,!1,u.f,D.al,t,t,t,t,t,t,t,1,t,t,!1,"\u2022",t,t,t,u.gaI8(),t,!1,t,!1,t,!0,t,D.ao,t,t,D.an,D.ak,t,t,t,t,t,t,G.e5,D.O,t,D.bl,t,D.Oh,t,t),1)
w=w.a===D.b?"Send":"G\u1eedi c\xe2u h\u1ecfi"
return A.a8(t,A.a4(A.a([v,D.aJ,new A.b9(new C.aQ5(u),A.a8(t,B.a4z,D.l,t,t,new A.as(D.m,t,t,A.aT(24),t,t,D.w),t,48,t,t,t,t,t,48),w,t,t)],x.p),D.n,D.f,D.i,0),D.l,t,t,D.mr,t,t,t,t,new A.N(16,12,16,s.r.d+12),t,t,t)}}
C.Ug.prototype={
O(){return new C.afg(null,null)}}
C.afg.prototype={
a1(){var w,v=this
v.af()
w=A.c6(null,D.z4,null,1,null,v)
w.DP()
v.d!==$&&A.cp()
v.d=w},
l(){var w=this.d
w===$&&A.b()
w.l()
this.anS()},
t(d){var w=this.d
w===$&&A.b()
return A.kf(w,new C.b7L(this),null)}}
C.Vv.prototype={
l(){var w=this,v=w.c2$
if(v!=null)v.I(w.gi7())
w.c2$=null
w.ab()},
bU(){this.cR()
this.cF()
this.i8()}}
C.B9.prototype={
t(d){var w=null,v=this.c
return new A.f6(!0,A.a8(D.E,new A.Cr(v*0.6,D.j,w),D.l,w,w,D.xy,w,v,w,w,w,w,w,v),w)}}
C.a2i.prototype={
t(d){var w,v,u,t,s,r=null,q=this.c,p=q.b,o=q.e,n=J.d2(o),m=n.b7(o,new C.aCJ()),l=x.bN,k=A.a([],l)
for(w=q.d,w=A.ca(w,0,A.cP(4,"count",x.S),A.J(w).c),v=w.$ti,w=new A.bI(w,w.gF(0),v.i("bI<az.E>")),v=v.i("az.E");w.q();){u=w.d
if(u==null)u=v.a(u)
k.push(new C.Al(C.bTD(u),C.bOl(u),!1,!1,new C.aCK(d,u),r))}l=A.a([],l)
for(o=n.iT(o,3),n=o.$ti,o=new A.bI(o,o.gF(0),n.i("bI<az.E>")),n=n.i("az.E");o.q();){t=o.d
if(t==null)t=n.a(t)
l.push(new C.Al(t.a,D.cV,!0,B.N9.n(0,t.b),new C.aCL(d,t),r))}o=x.cu
if(m){o=A.W(l,!0,o)
D.c.u(o,k)
s=o}else{o=A.W(k,!0,o)
D.c.u(o,l)
s=o}o=A.dP(D.bE,1)
q=A.W(C.bTB(q.a),!0,x.j)
if(p!=null)D.c.u(q,A.a([D.z,A.f(p,r,r,r,r,D.dH,r,r,r)],x.p))
q=A.a8(r,A.a_(q,D.q,D.f,D.i,0),D.l,r,r,new A.as(D.j,r,o,B.xp,r,r,D.w),r,r,r,r,D.n8,r,r,r)
o=x.p
q=A.a([new A.aM(A.b0(r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,!0,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r),!0,!1,!1,!1,q,r)],o)
if(s.length!==0)q.push(new A.P(D.fi,A.cO(D.ab,s,D.am,8,8),r))
return new A.P(D.df,A.a4(A.a([B.ayb,D.au,new A.ee(1,D.bh,A.a_(q,D.q,D.f,D.i,0),r)],o),D.q,D.f,D.i,0),r)}}
C.Al.prototype={
t(d){var w,v,u=this,t=null,s=u.f,r=s?D.j:D.m
if(s)w=D.a0
else w=u.e?D.j:D.F
s=u.e&&!s?A.dP(D.rh,1):t
v=A.aT(14)
return new A.b9(u.r,A.a8(t,A.a4(A.a([A.aQ(u.d,r,t,16),D.jn,new A.ee(1,D.bh,A.f(u.c,t,t,t,t,A.aL(t,t,r,t,t,t,t,t,t,t,t,13.5,t,t,D.I,t,t,!0,t,t,t,t,t,t,t,t),t,t,t),t)],x.p),D.n,D.f,D.a_,0),D.l,t,D.du,new A.as(w,t,s,v,t,t,D.w),t,t,t,t,D.zp,t,t,t),t,t,t)},
$0(){return this.e.$0()},
$1(d){return this.e.$1(d)},
$2(d,e){return this.e.$2(d,e)},
$1$2$onError(d,e,f){return this.e.$1$2$onError(d,e,f)},
$3(d,e,f){return this.e.$3(d,e,f)},
$4(d,e,f,g){return this.e.$4(d,e,f,g)},
$1$1(d,e){return this.e.$1$1(d,e)},
$4$cancelOnError$onDone$onError(d,e,f,g){return this.e.$4$cancelOnError$onDone$onError(d,e,f,g)},
$1$growable(d){return this.e.$1$growable(d)},
$1$highContrast(d){return this.e.$1$highContrast(d)},
$1$accessibilityFeatures(d){return this.e.$1$accessibilityFeatures(d)},
$1$locales(d){return this.e.$1$locales(d)},
$1$textScaleFactor(d){return this.e.$1$textScaleFactor(d)},
$1$platformBrightness(d){return this.e.$1$platformBrightness(d)},
$1$accessibleNavigation(d){return this.e.$1$accessibleNavigation(d)},
$1$semanticsEnabled(d){return this.e.$1$semanticsEnabled(d)},
$13$buttons$change$device$kind$physicalX$physicalY$pressure$pressureMax$scale$signalKind$timeStamp$viewId(d,e,f,g,h,i,j,k,l,m,n,o,p){return this.e.$13$buttons$change$device$kind$physicalX$physicalY$pressure$pressureMax$scale$signalKind$timeStamp$viewId(d,e,f,g,h,i,j,k,l,m,n,o,p)},
$15$buttons$change$device$kind$onRespond$physicalX$physicalY$pressure$pressureMax$scrollDeltaX$scrollDeltaY$signalKind$timeStamp$viewId(d,e,f,g,h,i,j,k,l,m,n,o,p,q,r){return this.e.$15$buttons$change$device$kind$onRespond$physicalX$physicalY$pressure$pressureMax$scrollDeltaX$scrollDeltaY$signalKind$timeStamp$viewId(d,e,f,g,h,i,j,k,l,m,n,o,p,q,r)},
$26$buttons$change$device$distance$distanceMax$kind$obscured$orientation$physicalX$physicalY$platformData$pressure$pressureMax$pressureMin$radiusMajor$radiusMax$radiusMin$radiusMinor$scale$scrollDeltaX$scrollDeltaY$signalKind$size$tilt$timeStamp$viewId(d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s,t,u,v,w,a0,a1,a2,a3,a4,a5){return this.e.$26$buttons$change$device$distance$distanceMax$kind$obscured$orientation$physicalX$physicalY$platformData$pressure$pressureMax$pressureMin$radiusMajor$radiusMax$radiusMin$radiusMinor$scale$scrollDeltaX$scrollDeltaY$signalKind$size$tilt$timeStamp$viewId(d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s,t,u,v,w,a0,a1,a2,a3,a4,a5)},
$3$data$details$event(d,e,f){return this.e.$3$data$details$event(d,e,f)},
$13$buttons$change$device$kind$physicalX$physicalY$pressure$pressureMax$signalKind$tilt$timeStamp$viewId(d,e,f,g,h,i,j,k,l,m,n,o,p){return this.e.$13$buttons$change$device$kind$physicalX$physicalY$pressure$pressureMax$signalKind$tilt$timeStamp$viewId(d,e,f,g,h,i,j,k,l,m,n,o,p)},
$1$0(d){return this.e.$1$0(d)},
$2$1(d,e,f){return this.e.$2$1(d,e,f)},
$1$end(d){return this.e.$1$end(d)},
$1$text(d){return this.e.$1$text(d)},
$1$line(d){return this.e.$1$line(d)},
$2$color(d,e){return this.e.$2$color(d,e)},
$2$withDrive(d,e){return this.e.$2$withDrive(d,e)},
$1$scheme(d){return this.e.$1$scheme(d)},
$1$style(d){return this.e.$1$style(d)},
$2$priority$scheduler(d,e){return this.e.$2$priority$scheduler(d,e)},
$1$allowPlatformDefault(d){return this.e.$1$allowPlatformDefault(d)},
$2$position(d,e){return this.e.$2$position(d,e)},
$1$debugBuildRoot(d){return this.e.$1$debugBuildRoot(d)},
$21$background$color$decoration$decorationColor$decorationStyle$decorationThickness$fontFamily$fontFamilyFallback$fontFeatures$fontSize$fontStyle$fontVariations$fontWeight$foreground$height$leadingDistribution$letterSpacing$locale$shadows$textBaseline$wordSpacing(d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s,t,u,v,w,a0){return this.e.$21$background$color$decoration$decorationColor$decorationStyle$decorationThickness$fontFamily$fontFamilyFallback$fontFeatures$fontSize$fontStyle$fontVariations$fontWeight$foreground$height$leadingDistribution$letterSpacing$locale$shadows$textBaseline$wordSpacing(d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s,t,u,v,w,a0)},
$12$ellipsis$fontFamily$fontSize$fontStyle$fontWeight$height$locale$maxLines$strutStyle$textAlign$textDirection$textHeightBehavior(d,e,f,g,h,i,j,k,l,m,n,o){return this.e.$12$ellipsis$fontFamily$fontSize$fontStyle$fontWeight$height$locale$maxLines$strutStyle$textAlign$textDirection$textHeightBehavior(d,e,f,g,h,i,j,k,l,m,n,o)},
$10$compactDateFormat$decimalFormat$fullYearFormat$localeName$longDateFormat$mediumDateFormat$shortDateFormat$shortMonthDayFormat$twoDigitZeroPaddedFormat$yearMonthFormat(d,e,f,g,h,i,j,k,l,m){return this.e.$10$compactDateFormat$decimalFormat$fullYearFormat$localeName$longDateFormat$mediumDateFormat$shortDateFormat$shortMonthDayFormat$twoDigitZeroPaddedFormat$yearMonthFormat(d,e,f,g,h,i,j,k,l,m)},
$10$dayFormat$decimalFormat$doubleDigitMinuteFormat$fullYearFormat$localeName$mediumDateFormat$singleDigitHourFormat$singleDigitMinuteFormat$singleDigitSecondFormat$weekdayFormat(d,e,f,g,h,i,j,k,l,m){return this.e.$10$dayFormat$decimalFormat$doubleDigitMinuteFormat$fullYearFormat$localeName$mediumDateFormat$singleDigitHourFormat$singleDigitMinuteFormat$singleDigitSecondFormat$weekdayFormat(d,e,f,g,h,i,j,k,l,m)},
$2$aspect(d,e){return this.e.$2$aspect(d,e)},
$1$findFirstFocus(d){return this.e.$1$findFirstFocus(d)},
$1$2$arguments(d,e,f){return this.e.$1$2$arguments(d,e,f)},
$2$type(d,e){return this.e.$2$type(d,e)},
$3$imperativeMatches(d,e,f){return this.e.$3$imperativeMatches(d,e,f)},
$3$pageKey(d,e,f){return this.e.$3$pageKey(d,e,f)},
$1$path(d){return this.e.$1$path(d)},
$1$matches(d){return this.e.$1$matches(d)},
$3$replace$state(d,e,f){return this.e.$3$replace$state(d,e,f)},
$2$path(d,e){return this.e.$2$path(d,e)},
$2$params(d,e){return this.e.$2$params(d,e)},
$3$onAction$onChange(d,e,f){return this.e.$3$onAction$onChange(d,e,f)},
$2$newRoute$oldRoute(d,e){return this.e.$2$newRoute$oldRoute(d,e)},
$2$after(d,e){return this.e.$2$after(d,e)},
$1$reversed(d){return this.e.$1$reversed(d)},
$1$2(d,e,f){return this.e.$1$2(d,e,f)},
$6$alignment$alignmentPolicy$curve$duration$targetRenderObject(d,e,f,g,h,i){return this.e.$6$alignment$alignmentPolicy$curve$duration$targetRenderObject(d,e,f,g,h,i)},
$2$alignmentPolicy(d,e){return this.e.$2$alignmentPolicy(d,e)},
$2$ignoreCurrentFocus(d,e){return this.e.$2$ignoreCurrentFocus(d,e)},
$3$alignmentPolicy$forward(d,e,f){return this.e.$3$alignmentPolicy$forward(d,e,f)},
$5$alignment$alignmentPolicy$curve$duration(d,e,f,g,h){return this.e.$5$alignment$alignmentPolicy$curve$duration(d,e,f,g,h)},
$1$range(d){return this.e.$1$range(d)},
$1$alpha(d){return this.e.$1$alpha(d)},
$2$reversed(d,e){return this.e.$2$reversed(d,e)},
$1$padding(d){return this.e.$1$padding(d)},
$5(d,e,f,g,h){return this.e.$5(d,e,f,g,h)},
$1$disableAnimations(d){return this.e.$1$disableAnimations(d)},
$3$textDirection(d,e,f){return this.e.$3$textDirection(d,e,f)},
$1$minimum(d){return this.e.$1$minimum(d)},
$4$boxHeightStyle$boxWidthStyle(d,e,f,g){return this.e.$4$boxHeightStyle$boxWidthStyle(d,e,f,g)},
$9$fontFamily$fontFamilyFallback$fontSize$fontStyle$fontWeight$forceStrutHeight$height$leading$leadingDistribution(d,e,f,g,h,i,j,k,l){return this.e.$9$fontFamily$fontFamilyFallback$fontSize$fontStyle$fontWeight$forceStrutHeight$height$leading$leadingDistribution(d,e,f,g,h,i,j,k,l)},
$3$dimensions$textScaler(d,e,f){return this.e.$3$dimensions$textScaler(d,e,f)},
$3$boxHeightStyle(d,e,f){return this.e.$3$boxHeightStyle(d,e,f)},
$3$includePlaceholders$includeSemanticsLabels(d,e,f){return this.e.$3$includePlaceholders$includeSemanticsLabels(d,e,f)},
$9$applyTextScaling$color$fill$grade$opacity$opticalSize$shadows$size$weight(d,e,f,g,h,i,j,k,l){return this.e.$9$applyTextScaling$color$fill$grade$opacity$opticalSize$shadows$size$weight(d,e,f,g,h,i,j,k,l)},
$1$color(d){return this.e.$1$color(d)},
$2$textDirection(d,e){return this.e.$2$textDirection(d,e)},
$2$primaryTextTheme$textTheme(d,e){return this.e.$2$primaryTextTheme$textTheme(d,e)},
$3$bodyColor$decorationColor$displayColor(d,e,f){return this.e.$3$bodyColor$decorationColor$displayColor(d,e,f)},
$1$fontFamily(d){return this.e.$1$fontFamily(d)},
$3$debugReport(d,e,f){return this.e.$3$debugReport(d,e,f)},
$3$cancel$down$reason(d,e,f){return this.e.$3$cancel$down$reason(d,e,f)},
$2$down$up(d,e){return this.e.$2$down$up(d,e)},
$1$down(d){return this.e.$1$down(d)},
$1$task(d){return this.e.$1$task(d)},
$1$oldWidget(d){return this.e.$1$oldWidget(d)},
$1$direction(d){return this.e.$1$direction(d)},
$9$ascent$baseline$descent$hardBreak$height$left$lineNumber$unscaledAscent$width(d,e,f,g,h,i,j,k,l){return this.e.$9$ascent$baseline$descent$hardBreak$height$left$lineNumber$unscaledAscent$width(d,e,f,g,h,i,j,k,l)},
$2$maxWidth$minWidth(d,e){return this.e.$2$maxWidth$minWidth(d,e)},
$2$maxHeight$minHeight(d,e){return this.e.$2$maxHeight$minHeight(d,e)},
$1$side(d){return this.e.$1$side(d)},
$2$value(d,e){return this.e.$2$value(d,e)},
$1$details(d){return this.e.$1$details(d)},
$11$borderRadius$color$containedInkWell$controller$customBorder$onRemoved$position$radius$rectCallback$referenceBox$textDirection(d,e,f,g,h,i,j,k,l,m,n){return this.e.$11$borderRadius$color$containedInkWell$controller$customBorder$onRemoved$position$radius$rectCallback$referenceBox$textDirection(d,e,f,g,h,i,j,k,l,m,n)},
$1$context(d){return this.e.$1$context(d)},
$2$color$fontSize(d,e){return this.e.$2$color$fontSize(d,e)},
$1$withDelay(d){return this.e.$1$withDelay(d)},
$2$minHeight$minWidth(d,e){return this.e.$2$minHeight$minWidth(d,e)},
$1$locationSettings(d){return this.e.$1$locationSettings(d)},
$3$context$exception$stack(d,e,f){return this.e.$3$context$exception$stack(d,e,f)},
$4$allowUpscaling$cacheHeight$cacheWidth(d,e,f,g){return this.e.$4$allowUpscaling$cacheHeight$cacheWidth(d,e,f,g)},
$2$onError(d,e){return this.e.$2$onError(d,e)},
$4$allowUpscaling$targetHeight$targetWidth(d,e,f,g){return this.e.$4$allowUpscaling$targetHeight$targetWidth(d,e,f,g)},
$2$getTargetSize(d,e){return this.e.$2$getTargetSize(d,e)},
$5$arguments$child$key$name$restorationId(d,e,f,g,h){return this.e.$5$arguments$child$key$name$restorationId(d,e,f,g,h)},
$1$5(d,e,f,g,h,i){return this.e.$1$5(d,e,f,g,h,i)},
$2$padding$viewPadding(d,e){return this.e.$2$padding$viewPadding(d,e)},
$3$sigmaX$sigmaY$tileMode(d,e,f){return this.e.$3$sigmaX$sigmaY$tileMode(d,e,f)},
$2$color$size(d,e){return this.e.$2$color$size(d,e)},
$1$selection(d){return this.e.$1$selection(d)},
$1$rect(d){return this.e.$1$rect(d)},
$4$curve$descendant$duration$rect(d,e,f,g){return this.e.$4$curve$descendant$duration$rect(d,e,f,g)},
$2$cause$from(d,e){return this.e.$2$cause$from(d,e)},
$1$composing(d){return this.e.$1$composing(d)},
$1$affinity(d){return this.e.$1$affinity(d)},
$3$code$details$message(d,e,f){return this.e.$3$code$details$message(d,e,f)},
$2$code$message(d,e){return this.e.$2$code$message(d,e)},
$3$context$style$withComposing(d,e,f){return this.e.$3$context$style$withComposing(d,e,f)},
$5$baseline$baselineOffset(d,e,f,g,h){return this.e.$5$baseline$baselineOffset(d,e,f,g,h)},
$1$bottom(d){return this.e.$1$bottom(d)},
$3$curve$duration$rect(d,e,f){return this.e.$3$curve$duration$rect(d,e,f)},
$2$affinity$extentOffset(d,e){return this.e.$2$affinity$extentOffset(d,e)},
$2$overscroll$scrollbars(d,e){return this.e.$2$overscroll$scrollbars(d,e)},
$2$initialRestore(d,e){return this.e.$2$initialRestore(d,e)},
$4$axis$rect(d,e,f,g){return this.e.$4$axis$rect(d,e,f,g)},
$2$baseOffset$extentOffset(d,e){return this.e.$2$baseOffset$extentOffset(d,e)},
$2$0(d,e){return this.e.$2$0(d,e)},
$1$extentOffset(d){return this.e.$1$extentOffset(d)},
$1$spellCheckService(d){return this.e.$1$spellCheckService(d)},
$2$composing$selection(d,e){return this.e.$2$composing$selection(d,e)},
$8$removeBottomInset$removeBottomPadding$removeLeftPadding$removeRightPadding$removeTopPadding(d,e,f,g,h,i,j,k){return this.e.$8$removeBottomInset$removeBottomPadding$removeLeftPadding$removeRightPadding$removeTopPadding(d,e,f,g,h,i,j,k)},
$7$removeBottomPadding$removeLeftPadding$removeRightPadding$removeTopPadding(d,e,f,g,h,i,j){return this.e.$7$removeBottomPadding$removeLeftPadding$removeRightPadding$removeTopPadding(d,e,f,g,h,i,j)},
$8$maintainBottomViewPadding$removeBottomPadding$removeLeftPadding$removeRightPadding$removeTopPadding(d,e,f,g,h,i,j,k){return this.e.$8$maintainBottomViewPadding$removeBottomPadding$removeLeftPadding$removeRightPadding$removeTopPadding(d,e,f,g,h,i,j,k)},
$1$floatingActionButtonScale(d){return this.e.$1$floatingActionButtonScale(d)},
$2$bottom$top(d,e){return this.e.$2$bottom$top(d,e)},
$1$removeBottom(d){return this.e.$1$removeBottom(d)},
$1$opacity(d){return this.e.$1$opacity(d)},
$3$foregroundColor$iconSize$overlayColor(d,e,f){return this.e.$3$foregroundColor$iconSize$overlayColor(d,e,f)},
$1$textScaler(d){return this.e.$1$textScaler(d)},
$1$height(d){return this.e.$1$height(d)},
$3$rect(d,e,f){return this.e.$3$rect(d,e,f)},
$4$displayFeatures$padding$viewInsets$viewPadding(d,e,f,g){return this.e.$4$displayFeatures$padding$viewInsets$viewPadding(d,e,f,g)},
$2$viewInsets$viewPadding(d,e){return this.e.$2$viewInsets$viewPadding(d,e)},
$2$left$right(d,e){return this.e.$2$left$right(d,e)},
$2$hitTest$paintTransform(d,e){return this.e.$2$hitTest$paintTransform(d,e)},
$3$crossAxisPosition$mainAxisPosition(d,e,f){return this.e.$3$crossAxisPosition$mainAxisPosition(d,e,f)},
$2$hitTest$paintOffset(d,e){return this.e.$2$hitTest$paintOffset(d,e)},
$1$borderSide(d){return this.e.$1$borderSide(d)},
$33$alignLabelWithHint$border$constraints$contentPadding$counterStyle$disabledBorder$enabledBorder$errorBorder$errorMaxLines$errorStyle$fillColor$filled$floatingLabelAlignment$floatingLabelBehavior$floatingLabelStyle$focusColor$focusedBorder$focusedErrorBorder$helperMaxLines$helperStyle$hintFadeDuration$hintStyle$hoverColor$iconColor$isCollapsed$isDense$labelStyle$prefixIconColor$prefixIconConstraints$prefixStyle$suffixIconColor$suffixIconConstraints$suffixStyle(d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s,t,u,v,w,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2){return this.e.$33$alignLabelWithHint$border$constraints$contentPadding$counterStyle$disabledBorder$enabledBorder$errorBorder$errorMaxLines$errorStyle$fillColor$filled$floatingLabelAlignment$floatingLabelBehavior$floatingLabelStyle$focusColor$focusedBorder$focusedErrorBorder$helperMaxLines$helperStyle$hintFadeDuration$hintStyle$hoverColor$iconColor$isCollapsed$isDense$labelStyle$prefixIconColor$prefixIconConstraints$prefixStyle$suffixIconColor$suffixIconConstraints$suffixStyle(d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s,t,u,v,w,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2)},
$2$enabled$hintMaxLines(d,e){return this.e.$2$enabled$hintMaxLines(d,e)},
$4$counterStyle$counterText$errorText$semanticCounterText(d,e,f,g){return this.e.$4$counterStyle$counterText$errorText$semanticCounterText(d,e,f,g)},
$2$counterText$semanticCounterText(d,e){return this.e.$2$counterText$semanticCounterText(d,e)},
$1$added(d){return this.e.$1$added(d)},
$2$color$fontWeight(d,e){return this.e.$2$color$fontWeight(d,e)},
$1$photos(d){return this.e.$1$photos(d)},
$2$defaultColor(d,e){return this.e.$2$defaultColor(d,e)},
$2$child$context(d,e){return this.e.$2$child$context(d,e)},
$1$velocity(d){return this.e.$1$velocity(d)},
$3$composing$selection$text(d,e,f){return this.e.$3$composing$selection$text(d,e,f)},
$2$errorText$hintText(d,e){return this.e.$2$errorText$hintText(d,e)},
$4$overscroll$physics$platform$scrollbars(d,e,f,g){return this.e.$4$overscroll$physics$platform$scrollbars(d,e,f,g)},
$6$gap$lines$weight(d,e,f,g,h,i){return this.e.$6$gap$lines$weight(d,e,f,g,h,i)},
$4$weight(d,e,f,g){return this.e.$4$weight(d,e,f,g)},
$4$gap(d,e,f,g){return this.e.$4$gap(d,e,f,g)},
$1$format(d){return this.e.$1$format(d)},
$4$in1$in2$operator$result(d,e,f,g){return this.e.$4$in1$in2$operator$result(d,e,f,g)},
$1$checks(d){return this.e.$1$checks(d)},
$8$enableDomStorage$enableJavaScript$headers$universalLinksOnly$useSafariVC$useWebView$webOnlyWindowName(d,e,f,g,h,i,j,k){return this.e.$8$enableDomStorage$enableJavaScript$headers$universalLinksOnly$useSafariVC$useWebView$webOnlyWindowName(d,e,f,g,h,i,j,k)},
$1$info(d){return this.e.$1$info(d)},
$2$category$name(d,e){return this.e.$2$category$name(d,e)},
$1$foregroundColor(d){return this.e.$1$foregroundColor(d)},
$3$max(d,e,f){return this.e.$3$max(d,e,f)},
$4$help$max(d,e,f,g){return this.e.$4$help$max(d,e,f,g)},
$3$help(d,e,f){return this.e.$3$help(d,e,f)},
$1$seaStatus(d){return this.e.$1$seaStatus(d)},
$1$days(d){return this.e.$1$days(d)},
$2$isClosing(d,e){return this.e.$2$isClosing(d,e)},
$3$color$defaultColor$disabledColor(d,e,f){return this.e.$3$color$defaultColor$disabledColor(d,e,f)},
$3$backgroundColor$color$defaultColor(d,e,f){return this.e.$3$backgroundColor$color$defaultColor(d,e,f)},
$3$color$defaultColor$selectedColor(d,e,f){return this.e.$3$color$defaultColor$selectedColor(d,e,f)},
$10$borderRadius$color$controller$customBorder$onRemoved$position$radius$rectCallback$referenceBox$textDirection(d,e,f,g,h,i,j,k,l,m){return this.e.$10$borderRadius$color$controller$customBorder$onRemoved$position$radius$rectCallback$referenceBox$textDirection(d,e,f,g,h,i,j,k,l,m)},
$2$backgroundColor$foregroundColor(d,e){return this.e.$2$backgroundColor$foregroundColor(d,e)},
$1$body(d){return this.e.$1$body(d)},
$2$sure(d,e){return this.e.$2$sure(d,e)},
$2$loose(d,e){return this.e.$2$loose(d,e)},
$2$english(d,e){return this.e.$2$english(d,e)},
$1$fragment(d){return this.e.$1$fragment(d)},
$1$small(d){return this.e.$1$small(d)},
$3$keep(d,e,f){return this.e.$3$keep(d,e,f)},
$1$more(d){return this.e.$1$more(d)},
$3$others(d,e,f){return this.e.$3$others(d,e,f)},
$2$asked$time(d,e){return this.e.$2$asked$time(d,e)},
$5$asked$on$price(d,e,f,g,h){return this.e.$5$asked$on$price(d,e,f,g,h)},
$4$asked$price(d,e,f,g){return this.e.$4$asked$price(d,e,f,g)},
$2$asked$price(d,e){return this.e.$2$asked$price(d,e)},
$3$asked$price$small(d,e,f){return this.e.$3$asked$price$small(d,e,f)},
$1$about(d){return this.e.$1$about(d)},
$2$onSmall(d,e){return this.e.$2$onSmall(d,e)},
$3$exact(d,e,f){return this.e.$3$exact(d,e,f)},
$1$maxScaleFactor(d){return this.e.$1$maxScaleFactor(d)},
$6$availableCameras$cameraDirection$isInitialized$isRunning$size$torchState(d,e,f,g,h,i){return this.e.$6$availableCameras$cameraDirection$isInitialized$isRunning$size$torchState(d,e,f,g,h,i)},
$7$cameraDirection$error$isInitialized$isRunning$size$torchState$zoomScale(d,e,f,g,h,i,j){return this.e.$7$cameraDirection$error$isInitialized$isRunning$size$torchState$zoomScale(d,e,f,g,h,i,j)},
$3$cancelOnError$onError(d,e,f){return this.e.$3$cancelOnError$onError(d,e,f)},
$3$onDone$onError(d,e,f){return this.e.$3$onDone$onError(d,e,f)},
$3$cancelOnError$onDone(d,e,f){return this.e.$3$cancelOnError$onDone(d,e,f)},
$1$zoomScale(d){return this.e.$1$zoomScale(d)},
$1$torchState(d){return this.e.$1$torchState(d)},
$3$isDiscrete$parentBox$sliderTheme(d,e,f){return this.e.$3$isDiscrete$parentBox$sliderTheme(d,e,f)},
$1$status(d){return this.e.$1$status(d)},
$2$duration$position(d,e){return this.e.$2$duration$position(d,e)},
$2$position$status(d,e){return this.e.$2$position$status(d,e)},
$2$flat$full(d,e){return this.e.$2$flat$full(d,e)},
$3$back$out$places(d,e,f){return this.e.$3$back$out$places(d,e,f)},
$1$scrollbars(d){return this.e.$1$scrollbars(d)},
$1$dividerColor(d){return this.e.$1$dividerColor(d)},
$1$own(d){return this.e.$1$own(d)},
$6$credit$kind$name$photo$stamps$title(d,e,f,g,h,i){return this.e.$6$credit$kind$name$photo$stamps$title(d,e,f,g,h,i)},
$1$maxWidth(d){return this.e.$1$maxWidth(d)},
$6(d,e,f,g,h,i){return this.e.$6(d,e,f,g,h,i)},
$1$photo(d){return this.e.$1$photo(d)},
$3$counterText$errorMaxLines$errorText(d,e,f){return this.e.$3$counterText$errorMaxLines$errorText(d,e,f)},
$1$counterText(d){return this.e.$1$counterText(d)},
$2$back$out(d,e){return this.e.$2$back$out(d,e)},
$1$border(d){return this.e.$1$border(d)},
$8(d,e,f,g,h,i,j,k){return this.e.$8(d,e,f,g,h,i,j,k)},
$1$errorText(d){return this.e.$1$errorText(d)},
$3$children$icon$title(d,e,f){return this.e.$3$children$icon$title(d,e,f)},
$2$outbound(d,e){return this.e.$2$outbound(d,e)},
$3$back$days$out(d,e,f){return this.e.$3$back$days$out(d,e,f)},
$3$back$note$out(d,e,f){return this.e.$3$back$note$out(d,e,f)},
$3$alignment$duration(d,e,f){return this.e.$3$alignment$duration(d,e,f)},
$1$fontWeight(d){return this.e.$1$fontWeight(d)},
$1$fontSize(d){return this.e.$1$fontSize(d)},
$3$back$out$skipped(d,e,f){return this.e.$3$back$out$skipped(d,e,f)},
$2$gap(d,e){return this.e.$2$gap(d,e)},
$2$chunkCallback(d,e){return this.e.$2$chunkCallback(d,e)},
$3$hasGesture$source(d,e,f){return this.e.$3$hasGesture$source(d,e,f)},
$1$center(d){return this.e.$1$center(d)},
$4$hasGesture$source(d,e,f,g){return this.e.$4$hasGesture$source(d,e,f,g)},
$5$hasGesture$offset$source(d,e,f,g,h){return this.e.$5$hasGesture$offset$source(d,e,f,g,h)},
$2$camera$tileZoom(d,e){return this.e.$2$camera$tileZoom(d,e)},
$2$fadeIn$instantaneous(d,e){return this.e.$2$fadeIn$instantaneous(d,e)},
$1$fadeIn(d){return this.e.$1$fadeIn(d)},
$3$bodyColor$displayColor$fontFamily(d,e,f){return this.e.$3$bodyColor$displayColor$fontFamily(d,e,f)},
$14$actionIconTheme$appBarTheme$cardTheme$colorScheme$dialogTheme$dividerColor$elevatedButtonTheme$inputDecorationTheme$outlinedButtonTheme$popupMenuTheme$scaffoldBackgroundColor$tabBarTheme$textButtonTheme$textTheme(d,e,f,g,h,i,j,k,l,m,n,o,p,q){return this.e.$14$actionIconTheme$appBarTheme$cardTheme$colorScheme$dialogTheme$dividerColor$elevatedButtonTheme$inputDecorationTheme$outlinedButtonTheme$popupMenuTheme$scaffoldBackgroundColor$tabBarTheme$textButtonTheme$textTheme(d,e,f,g,h,i,j,k,l,m,n,o,p,q)},
$1$includeChildren(d){return this.e.$1$includeChildren(d)},
$2$isRunning$torchState(d,e){return this.e.$2$isRunning$torchState(d,e)},
$5$elevationAdjustment$parentPaintClipRect$parentSemanticsClipRect$result$siblingNodes(d,e,f,g,h){return this.e.$5$elevationAdjustment$parentPaintClipRect$parentSemanticsClipRect$result$siblingNodes(d,e,f,g,h)},
$1$config(d){return this.e.$1$config(d)},
$2$descendant$rect(d,e){return this.e.$2$descendant$rect(d,e)},
$1$3$onlyFirst(d,e,f,g){return this.e.$1$3$onlyFirst(d,e,f,g)},
$3$oldLayer(d,e,f){return this.e.$3$oldLayer(d,e,f)},
$2$oldLayer(d,e){return this.e.$2$oldLayer(d,e)},
$1$oldLayer(d){return this.e.$1$oldLayer(d)},
$3$offset$oldLayer(d,e,f){return this.e.$3$offset$oldLayer(d,e,f)},
$4$height$offset$width(d,e,f,g){return this.e.$4$height$offset$width(d,e,f,g)},
$4$isDiscrete$offset$parentBox$sliderTheme(d,e,f,g){return this.e.$4$isDiscrete$offset$parentBox$sliderTheme(d,e,f,g)},
$10$enableAnimation$isDiscrete$isEnabled$parentBox$secondaryOffset$sliderTheme$textDirection$thumbCenter(d,e,f,g,h,i,j,k,l,m){return this.e.$10$enableAnimation$isDiscrete$isEnabled$parentBox$secondaryOffset$sliderTheme$textDirection$thumbCenter(d,e,f,g,h,i,j,k,l,m)},
$12$activationAnimation$enableAnimation$isDiscrete$labelPainter$parentBox$sizeWithOverflow$sliderTheme$textDirection$textScaleFactor$value(d,e,f,g,h,i,j,k,l,m,n,o){return this.e.$12$activationAnimation$enableAnimation$isDiscrete$labelPainter$parentBox$sizeWithOverflow$sliderTheme$textDirection$textScaleFactor$value(d,e,f,g,h,i,j,k,l,m,n,o)},
$4$isComplexHint$willChangeHint(d,e,f,g){return this.e.$4$isComplexHint$willChangeHint(d,e,f,g)},
$6$filterQuality$freeze$height$offset$width(d,e,f,g,h,i){return this.e.$6$filterQuality$freeze$height$offset$width(d,e,f,g,h,i)},
$3$clipBehavior$oldLayer(d,e,f){return this.e.$3$clipBehavior$oldLayer(d,e,f)},
$2$doAntiAlias(d,e){return this.e.$2$doAntiAlias(d,e)},
$3$blendMode$oldLayer(d,e,f){return this.e.$3$blendMode$oldLayer(d,e,f)},
$2$filterQuality(d,e){return this.e.$2$filterQuality(d,e)},
$6$oldLayer(d,e,f,g,h,i){return this.e.$6$oldLayer(d,e,f,g,h,i)},
$4$textDirection(d,e,f,g){return this.e.$4$textDirection(d,e,f,g)},
$1$maximum(d){return this.e.$1$maximum(d)},
$1$strokeAlign(d){return this.e.$1$strokeAlign(d)},
$6$blend$blendMode(d,e,f,g,h,i){return this.e.$6$blend$blendMode(d,e,f,g,h,i)},
$5$borderRadius$shape$textDirection(d,e,f,g,h){return this.e.$5$borderRadius$shape$textDirection(d,e,f,g,h)},
$2$radius(d,e){return this.e.$2$radius(d,e)},
$6$gapExtent$gapPercentage$gapStart$textDirection(d,e,f,g,h,i){return this.e.$6$gapExtent$gapPercentage$gapStart$textDirection(d,e,f,g,h,i)},
$2$parentUsesSize(d,e){return this.e.$2$parentUsesSize(d,e)},
$1$width(d){return this.e.$1$width(d)},
$1$maxHeight(d){return this.e.$1$maxHeight(d)},
$2$maxExtent$minExtent(d,e){return this.e.$2$maxExtent$minExtent(d,e)},
$1$maxExtent(d){return this.e.$1$maxExtent(d)},
$4$isScrolling$newPosition$oldPosition$velocity(d,e,f,g){return this.e.$4$isScrolling$newPosition$oldPosition$velocity(d,e,f,g)},
$2$from$to(d,e){return this.e.$2$from$to(d,e)},
$2$bottomNavigationBarTop$floatingActionButtonArea(d,e){return this.e.$2$bottomNavigationBarTop$floatingActionButtonArea(d,e)}}
var z=a.updateTypes(["bF(nC)","o(lR)","o(kw)","~()","o(hX)","o(CK)","k(dK)","wH(aB)","o(xn)","k(+item,score(jM,G),+item,score(jM,G))","k(kw,kw)","h(h)","o(f7)","o(+after,part(k,nC))","o(bF)","af<~>()","o(dK)","k(+(k,f7),+(k,f7))","o(+(k,f7))","~(f7,nC{asked!o,on:o?,price!o})","~(h)","o(q2)","af<L<jM>>()","h(c5)","Bj({loadFerry:af<lk>()?,loadNews:af<L<jM>>()?,loadWeather:af<pj?>()?,now:ak()})"])
C.bfc.prototype={
$1(d){return B.Vd},
$S:z+7}
C.asR.prototype={
$0(){return $.bjG=null},
$S:24}
C.bhu.prototype={
$1(d){var w,v,u,t,s,r,q,p,o={},n=d.h(0,1)
n.toString
o.a=n
n=x.U
w=A.cy(new A.C(B.of,new C.bhs(o),n))
if(w!=null){v=D.d.eH(w,o.a)
o.a=w[0]}else v=0
for(u=d.h(0,2).split(""),t=u.length,s=0;s<t;++s){r=u[s]
q=B.avy.h(0,r)
p=q==null?null:q.h(0,o.a)
o.a=p==null?o.a:p
if(D.c.n(B.Br,r))v=D.c.eH(B.Br,r)+1}n=A.cy(new A.C(B.of,new C.bht(o),n))
n=n==null?null:J.aK(n,v)
return n==null?o.a:n},
$S:16}
C.bhs.prototype={
$1(d){return D.d.n(d,this.a.a)},
$S:8}
C.bht.prototype={
$1(d){return d[0]===this.a.a},
$S:8}
C.bhv.prototype={
$1(d){var w=D.c.ja(B.of,new C.bhq(d))
return J.aK(D.c.ja(B.of,new C.bhr(d)),D.d.eH(w,d.h(0,1)[1]))+w[0]},
$S:16}
C.bhq.prototype={
$1(d){return D.d.n(d,this.a.h(0,1)[1])},
$S:8}
C.bhr.prototype={
$1(d){return d[0]===this.a.h(0,1)[0]},
$S:8}
C.bhI.prototype={
$2(d,e){return d.a.aH(0,e.a)},
$S:860}
C.baa.prototype={
$1(d){var w=d==="May"||d==="March"?"in "+d.toLowerCase():d.toLowerCase()
return this.a.W(w,!0)!=null},
$S:8}
C.bab.prototype={
$1(d){var w=this.a.a
return this.b?d.b.a[4]===w:A.a1(d.a)===w},
$S:861}
C.bb0.prototype={
$1(d){var w=d.b,v=w.a,u=v[6]
v=v[0]
v=$.d().a===D.b?v:u
return"\u2022 "+v+": "+C.bbq(w,d.c)},
$S:862}
C.bcO.prototype={
$1(d){return d.a},
$S:z+4}
C.bcP.prototype={
$1(d){return!d.a},
$S:z+4}
C.bcQ.prototype={
$1(d){return!D.d.a7(d,"/trip/edit")},
$S:8}
C.bbw.prototype={
$2(d,e){var w,v,u
if(this.a.c||this.b!=null)w=A.ahe(d,e)
else{v=d.x
v=v.length!==0&&!D.d.a7(v,"[")?0:1
u=e.x
w=v-(u.length!==0&&!D.d.a7(u,"[")?0:1)}if(w!==0)v=w
else{v=this.c
u=v.h(0,d.a)
u.toString
v=v.h(0,e.a)
v.toString
v=u-v}return v},
$S:63}
C.bau.prototype={
$2(d,e){var w,v
if(this.a.c)w=A.ahe(d,e)
else{w=d.f
w=w.length!==0&&!D.d.a7(w,"[")?0:1
v=e.f
w-=v.length!==0&&!D.d.a7(v,"[")?0:1}return w},
$S:63}
C.bav.prototype={
$1(d){var w=d.x
return w.length!==0&&!D.d.a7(w,"[")},
$S:7}
C.bbI.prototype={
$1(d){return d.a==="t1"},
$S:7}
C.bbn.prototype={
$1(d){return d.Q===D.dF&&d.a!=="sight_daobe"},
$S:43}
C.bbo.prototype={
$1(d){var w=d.b,v=d.CW.a
return D.c.gN(($.d().a===D.b?v:w).split(" ("))},
$S:110}
C.bhB.prototype={
$1(d){var w=d.x
return w.length!==0&&!D.d.a7(w,"[")},
$S:7}
C.bhC.prototype={
$1(d){return d.a},
$S:39}
C.bhQ.prototype={
$1(d){return"."},
$S:16}
C.bdj.prototype={
$1(d){return d.length!==0},
$S:8}
C.bdk.prototype={
$1(d){return this.a.jx(d,this.b)},
$S:863}
C.bbE.prototype={
$1(d){return d.c===this.a},
$S:57}
C.bbF.prototype={
$2(d,e){return D.d.aH(D.d.bd(d.a,5,"0"),D.d.bd(e.a,5,"0"))},
$S:174}
C.bdl.prototype={
$1(d){return d.b},
$S:78}
C.bdm.prototype={
$2(d,e){return d<e?d:e},
$S:42}
C.bdn.prototype={
$1(d){return d.a},
$S:78}
C.bdo.prototype={
$2(d,e){return d>e?d:e},
$S:42}
C.akx.prototype={
$2(d,e){return d+e.b},
$S:864}
C.bef.prototype={
$1(d){return"\u2022 "+d},
$S:20}
C.beg.prototype={
$1(d){return"\u2022 "+A.j(D.ah.h(0,d))},
$S:20}
C.ba7.prototype={
$1(d){var w,v,u,t,s=A.a([],x.K)
for(w=$.bid(),v=0;v<5;++v)D.c.u(s,w[v].e)
u=D.c.ja(s,new C.ba6(this.a))
s=A.aW(u.b)
w=u.c
w=w==null?null:A.aW(w)
t=$.d().a===D.b?B.adb:B.afd
return new C.bF(s,w,"/handbook",D.p,B.a1,t,A.aW(u.a),null,null)},
$S:z+0}
C.ba6.prototype={
$1(d){return d.a===this.a},
$S:z+8}
C.b99.prototype={
$0(){return A.a([C.j6()],x.n)},
$S:14}
C.b9a.prototype={
$0(){return A.a([C.j6()],x.n)},
$S:14}
C.b9b.prototype={
$1(d){var w,v,u=$.d(),t=u.a===D.b,s=t?"The two ports:\n\n\u2022 Sa K\u1ef3 port (mainland): 0255 3626 431\n\u2022 B\u1ebfn \u0110\xecnh port (L\xfd S\u01a1n): 0255 3879 999":"S\u1ed1 hai c\u1ea3ng:\n\n\u2022 C\u1ea3ng Sa K\u1ef3 (\u0111\u1ea5t li\u1ec1n): 0255 3626 431\n\u2022 C\u1ea3ng B\u1ebfn \u0110\xecnh (L\xfd S\u01a1n): 0255 3879 999"
t=t?"Call Sa K\u1ef3 for ferries to the island, and B\u1ebfn \u0110\xecnh for ferries back.":"H\u1ecfi gi\u1edd t\xe0u ra \u0111\u1ea3o th\xec g\u1ecdi Sa K\u1ef3, h\u1ecfi t\xe0u v\u1ec1 th\xec g\u1ecdi B\u1ebfn \u0110\xecnh."
w=A.a([C.j6(),C.GV()],x.n)
u=u.a===D.b
v=u?B.ao9:B.amx
return new C.bF(s,t,"/booking?seg=tau",D.p,w,v,u?"port":"c\u1ea3ng",null,null)},
$S:z+0}
C.b9m.prototype={
$0(){return A.a([C.j6()],x.n)},
$S:14}
C.b9t.prototype={
$0(){return A.a([C.j6()],x.n)},
$S:14}
C.b9u.prototype={
$1(d){return C.bcV(!1)},
$S:z+0}
C.b9v.prototype={
$1(d){return C.VZ("stay",d,null)},
$S:z+0}
C.b9w.prototype={
$0(){return A.a([C.GV()],x.n)},
$S:14}
C.b9x.prototype={
$1(d){return C.bxY(new C.kw("shop_market",null,D.c.ja($.cq().gbI(),new C.b96()),0,0))},
$S:z+0}
C.b96.prototype={
$1(d){return d.a==="shop_market"},
$S:11}
C.b9y.prototype={
$1(d){return C.bQh()},
$S:z+0}
C.b9z.prototype={
$1(d){var w,v=$.d(),u=C.VZ("eat",C.dU(v.a===D.b?"dinner restaurant":"qu\xe1n \u0103n bu\u1ed5i t\u1ed1i"),null)
v=v.a===D.b
w=v?"The app has no nightlife information yet. You could watch the sunset at T\xf2 V\xf2 Gate and then have dinner.":"App ch\u01b0a c\xf3 th\xf4ng tin v\u1ec1 ch\u1ed7 vui ch\u01a1i bu\u1ed5i t\u1ed1i. B\u1ea1n c\xf3 th\u1ec3 ng\u1eafm ho\xe0ng h\xf4n \u1edf C\u1ed5ng T\xf2 V\xf2 r\u1ed3i \u0111i \u0103n."
v=v?B.aoY:B.afA
return new C.bF(w+"\n\n"+u.a,u.b,u.c,D.p,B.a1,v,u.r,null,null)},
$S:z+0}
C.b9c.prototype={
$1(d){var w,v,u,t=this.a,s=x.L,r=A.W(new A.C(D.bF,new C.b94(t),s),!0,s.i("E.E"))
s=$.d()
w=s.a
t=t.a
t=w===D.b?t.b:t.a
w=A.ca(r,0,A.cP(6,"count",x.S),A.J(r).c)
w=new A.a0(w,new C.b95(),w.$ti.i("a0<az.E,h>")).L(0,"\n")
v=r.length
if(v>6){v=""+(v-6)
u="C\xf2n "+v+" n\u01a1i n\u1eefa trong trang \u0110i\u1ec3m \u0111\u1ebfn."
v+=" more on the page Places to see."
v="\n\n"+(s.a===D.b?v:u)}else v=""
s=s.a===D.b
u=s?"These are places of worship. Dress modestly and keep quiet.":"\u0110\xe2y l\xe0 n\u01a1i th\u1edd t\u1ef1: m\u1eb7c k\xedn \u0111\xe1o v\xe0 gi\u1eef y\xean l\u1eb7ng."
s=s?B.a8b:B.ajC
return new C.bF(t+":\n\n"+w+v,u,"/sights",D.p,B.a1,s,null,null,null)},
$S:z+0}
C.b94.prototype={
$1(d){return d.Q===this.a.b},
$S:43}
C.b95.prototype={
$1(d){var w=d.b,v=d.CW.a
return"\u2022 "+($.d().a===D.b?v:w)},
$S:110}
C.b9d.prototype={
$1(d){var w=D.c.ja($.ai1(),new C.b93(this.a)),v=w.a,u=A.aW(v),t=A.aW(w.b),s=A.aW(w.c),r=$.d().a===D.b,q=r?"Some years the dates change, so ask before you buy tickets.":"C\xf3 n\u0103m ng\xe0y l\u1ec5 thay \u0111\u1ed5i, n\xean h\u1ecfi tr\u01b0\u1edbc khi \u0111\u1eb7t v\xe9."
r=r?B.ake:B.acU
return new C.bF(u+": "+t+".\n\n"+s,q,"/handbook",D.p,B.a1,r,A.aW(v),null,null)},
$S:z+0}
C.b93.prototype={
$1(d){return d.a===this.a.a},
$S:z+5}
C.b9e.prototype={
$1(d){var w,v,u,t,s="pharmacy"
if(C.bmQ(s).length!==0){w=$.d().a===D.b
v=w?"Pharmacies in the app:":"Nh\xe0 thu\u1ed1c c\xf3 trong app:"
u=w?"Call before you go. For a doctor or an emergency, go to the Medical Center near B\u1ebfn \u0110\xecnh port, or call 0255 3867 211.":"N\xean g\u1ecdi h\u1ecfi tr\u01b0\u1edbc. C\u1ea7n kh\xe1m b\u1ec7nh ho\u1eb7c c\u1ea5p c\u1ee9u, b\u1ea1n t\u1edbi Trung t\xe2m Y t\u1ebf Qu\xe2n d\xe2n y, g\u1ea7n c\u1ea3ng B\u1ebfn \u0110\xecnh, ho\u1eb7c g\u1ecdi 0255 3867 211."
v=C.byq(s,v,w?B.Cm:B.Cq,u)
w=v}else{w=$.d()
v=w.a===D.b
u=v?"I do not have the address of a pharmacy on the island. For medicine or a doctor, go to the Medical Center near B\u1ebfn \u0110\xecnh port, or call 0255 3867 211.":"M\xecnh ch\u01b0a c\xf3 \u0111\u1ecba ch\u1ec9 nh\xe0 thu\u1ed1c n\xe0o tr\xean \u0111\u1ea3o. C\u1ea7n thu\u1ed1c ho\u1eb7c kh\xe1m b\u1ec7nh, b\u1ea1n t\u1edbi Trung t\xe2m Y t\u1ebf Qu\xe2n d\xe2n y, g\u1ea7n c\u1ea3ng B\u1ebfn \u0110\xecnh, ho\u1eb7c g\u1ecdi 0255 3867 211."
v=v?"Bring enough of your daily medicine from home.":"Thu\u1ed1c u\u1ed1ng h\u1eb1ng ng\xe0y n\xean mang \u0111\u1ee7 t\u1eeb nh\xe0."
t=A.a([C.ti(),C.VJ()],x.n)
v=new C.bF(u,v,"/map?point=health_center",D.p,t,w.a===D.b?B.Cm:B.Cq,null,null,null)
w=v}return w},
$S:z+0}
C.b9f.prototype={
$0(){return A.a([C.bcH()],x.n)},
$S:14}
C.b9g.prototype={
$0(){return A.a([C.bcH()],x.n)},
$S:14}
C.b9h.prototype={
$1(d){var w,v=null,u="owner_name",t=$.bV(),s="L\xfd S\u01a1n Go l\xe0 app du l\u1ecbch ri\xeang cho \u0111\u1ea3o L\xfd S\u01a1n, do "+(t.bs(u).length===0?"ng\u01b0\u1eddi d\xe2n tr\xean \u0111\u1ea3o":t.bs(u))+" l\xe0m. App gom l\u1ecbch t\xe0u, n\u01a1i \u1edf, qu\xe1n \u0103n, b\u1ea3n \u0111\u1ed3 v\xe0 chuy\u1ec7n k\u1ec3 v\u1ec1 \u0111\u1ea3o v\xe0o m\u1ed9t ch\u1ed7."
t="L\xfd S\u01a1n Go is a travel app just for L\xfd S\u01a1n island, made by "+(t.bs(u).length===0?"people who live here":t.bs(u))+". It brings ferry times, stays, food, the map and island stories together."
w=$.d().a===D.b
t=w?t:s
return new C.bF(t,v,"/privacy",D.p,B.a1,w?B.aqE:B.acc,v,v,v)},
$S:z+0}
C.b9i.prototype={
$1(d){var w,v,u,t=null,s="owner_contact",r=$.bV()
if(r.bs(s).length===0){r=$.d()
w=r.a===D.b?"The app is still adding a contact address, so I have no number for you yet. For ferries call the port, and for rooms, food and tours call the business directly.":"App \u0111ang b\u1ed5 sung \u0111\u1ecba ch\u1ec9 li\xean h\u1ec7, n\xean m\xecnh ch\u01b0a c\xf3 s\u1ed1 \u0111\u1ec3 b\u1ea1n g\u1ecdi. H\u1ecfi v\u1ec1 t\xe0u th\xec g\u1ecdi c\u1ea3ng, h\u1ecfi v\u1ec1 ph\xf2ng, qu\xe1n, tour th\xec g\u1ecdi th\u1eb3ng c\u01a1 s\u1edf."
v=w
w=r
r=v}else{w="B\u1ea1n li\xean h\u1ec7 ng\u01b0\u1eddi l\xe0m app \u1edf \u0111\xe2y: "+r.bs(s)+"."
r="You can reach the people who make the app here: "+r.bs(s)+"."
u=$.d()
r=u.a===D.b?r:w
w=u}u=A.a([C.j6()],x.n)
return new C.bF(r,t,"/privacy",D.p,u,w.a===D.b?B.ae9:B.aaZ,t,t,t)},
$S:z+0}
C.bev.prototype={
$1(d){return"\u2022 "+A.aW(d.b)+": "+A.aW(d.c)},
$S:866}
C.bc8.prototype={
$1(d){var w,v,u,t,s,r=this,q=null,p=r.a,o=$.d(),n=o.a===D.b
p=n?p.b:p.a
w=r.b
if(w==null)n=q
else n=n?w.b:w.a
w=r.c
v=w==null
if(v)w=r.d
u=A.a([],x.s)
if(!v&&r.d!=null)u.push(r.d)
v=r.e
v=v==null?q:v.$0()
if(v==null)v=B.a1
o=o.a===D.b
t=o?r.f:r.r
s=r.w
if(s==null)o=q
else o=o?s.b:s.a
return new C.bF(p,n,w,u,v,t,o,q,q)},
$S:z+0}
C.bbO.prototype={
$0(){return A.a([C.j6()],x.n)},
$S:14}
C.bbP.prototype={
$1(d){var w,v,u,t,s=this.a,r=D.c.ja(D.og,new C.bbN(s)),q=r.b,p=A.aW(q),o=r.f
o=new A.a0(o,A.ahh(),A.J(o).i("a0<1,h>")).L(0," ")
w=s.a
if(w==="toiden"){w=$.d()
v=w.a===D.b?"These are food, not medicine. The app has no prices yet, ask the seller.":"\u0110\xe2y l\xe0 th\u1ef1c ph\u1ea9m, kh\xf4ng thay thu\u1ed1c ch\u1eefa b\u1ec7nh. App ch\u01b0a c\xf3 gi\xe1, b\u1ea1n h\u1ecfi n\u01a1i b\xe1n."
u=v
v=w
w=u}else if(w!=="hanh"){w=$.d()
v=w.a===D.b?"The app has no prices yet, ask the seller.":"App ch\u01b0a c\xf3 gi\xe1, b\u1ea1n h\u1ecfi n\u01a1i b\xe1n."
u=v
v=w
w=u}else{w=$.d()
v=w.a===D.b?"Farmers plant about 185 hectares of shallots each season, B\xe1o V\u0103n H\xf3a reports.":"Theo B\xe1o V\u0103n H\xf3a, m\u1ed7i v\u1ee5 \u0111\u1ea3o tr\u1ed3ng kho\u1ea3ng 185 ha h\xe0nh t\xedm."
u=v
v=w
w=u}t=A.a([],x.s)
if(s.a==="hanh")t.push("https://baovanhoa.vn/dac-khu-ly-son-huong-den-san-xuat-hanh-tim-an-toan-nang-gia-tri-nong-san-270212.html")
s=v.a===D.b?B.tX:B.ui
return new C.bF(p+": "+o,w,"/specialties",t,B.a1,s,A.aW(q),null,null)},
$S:z+0}
C.bbN.prototype={
$1(d){return d.a===this.a.a},
$S:203}
C.bbQ.prototype={
$0(){return A.a([new A.fN($.d().a===D.b?"Call L\xfd S\u01a1n police":"G\u1ecdi C\xf4ng an L\xfd S\u01a1n","0255 3867 231")],x.n)},
$S:14}
C.bc0.prototype={
$0(){return A.a([C.bcH()],x.n)},
$S:14}
C.bc1.prototype={
$0(){return A.a([C.VJ(),C.ti()],x.n)},
$S:14}
C.bc2.prototype={
$0(){return A.a([C.j6()],x.n)},
$S:14}
C.bc3.prototype={
$0(){return A.a([C.j6()],x.n)},
$S:14}
C.bc4.prototype={
$0(){return A.a([C.j6()],x.n)},
$S:14}
C.bc5.prototype={
$0(){return A.a([C.j6()],x.n)},
$S:14}
C.bc6.prototype={
$1(d){var w,v,u,t,s,r,q,p,o=null,n=A.a([],x.x)
for(w=$.by().gbI(),v=w.length,u=0;u<v;++u){t=w[u]
s=!1
if(t.c==="stay")if(t.h9(new A.ak(Date.now(),0,!1))!==D.dK){s=A.a7("\u0111\xf3n (?:kh\xe1ch )?(?:\u1edf |t\u1ea1i |t\u1eadn )?c\u1ea3ng",!0,!1,!1)
s=s.b.test((t.r+" "+t.w).toLowerCase())}if(s)n.push(t)}r=A.ca(n,0,A.cP(3,"count",x.S),x.J).cq(0)
if(r.length===0)n=""
else{n=$.d()
w=n.a===D.b?"Stays that say they help with pickup at the port":"N\u01a1i \u1edf ghi l\xe0 c\xf3 h\u1ed7 tr\u1ee3 \u0111\xf3n \u1edf c\u1ea3ng"
v=A.a([],x.s)
for(s=r.length,u=0;u<r.length;r.length===s||(0,A.z)(r),++u){t=r[u]
q=t.b
if(n.a===D.b){p=D.ah.h(0,q)
q=p==null?q:p}p=t.f
if(p.length!==0&&!D.d.a7(p,"["))p=", "+(n.a===D.b?"phone":"\u0110T")+" "+p
else p=""
v.push("\u2022 "+q+p)}n=w+":\n\n"+D.c.L(v,"\n")+"\n\n"}w=$.d().a===D.b
v=w?"For other places, ask when you book if they pick you up and if it is free, and send your arrival time. If nobody meets you, there are motorbike taxis at the gate of B\u1ebfn \u0110\xecnh port.":"Ch\u1ed7 kh\xe1c th\xec b\u1ea1n h\u1ecfi khi \u0111\u1eb7t ph\xf2ng: c\xf3 \u0111\xf3n kh\xf4ng, c\xf3 t\xednh ti\u1ec1n kh\xf4ng, v\xe0 g\u1eedi gi\u1edd t\xe0u c\u1eadp b\u1ebfn. Kh\xf4ng c\xf3 ai \u0111\xf3n th\xec c\u1ed5ng c\u1ea3ng B\u1ebfn \u0110\xecnh c\xf3 xe \xf4m."
w=w?B.Bs:B.Ck
return new C.bF(n+v,o,"/booking?seg=stay",D.p,B.a1,w,o,o,o)},
$S:z+0}
C.bc7.prototype={
$0(){var w=A.aW("G\u1ecdi 1800 6838"),v=$.d().a===D.b?"Call L\xfd S\u01a1n police":"G\u1ecdi C\xf4ng an L\xfd S\u01a1n"
return A.a([new A.fN(w,"1800 6838"),new A.fN(v,"0255 3867 231")],x.n)},
$S:14}
C.bbR.prototype={
$0(){var w=$.d().a===D.b?"Call L\xfd S\u01a1n police":"G\u1ecdi C\xf4ng an L\xfd S\u01a1n"
return A.a([new A.fN(w,"0255 3867 231"),C.j6()],x.n)},
$S:14}
C.bbS.prototype={
$0(){return A.a([C.ti()],x.n)},
$S:14}
C.bbT.prototype={
$0(){return A.a([C.j6()],x.n)},
$S:14}
C.bbU.prototype={
$0(){return A.a([C.ti()],x.n)},
$S:14}
C.bbV.prototype={
$0(){return A.a([new A.fN($.d().a===D.b?"Call L\xfd S\u01a1n police":"G\u1ecdi C\xf4ng an L\xfd S\u01a1n","0255 3867 231")],x.n)},
$S:14}
C.bbW.prototype={
$0(){return A.a([C.ti()],x.n)},
$S:14}
C.bbX.prototype={
$0(){return A.a([C.VJ(),C.ti()],x.n)},
$S:14}
C.bbY.prototype={
$0(){return A.a([C.ti()],x.n)},
$S:14}
C.bbZ.prototype={
$0(){return A.a([C.j6()],x.n)},
$S:14}
C.bc_.prototype={
$0(){return A.a([C.j6()],x.n)},
$S:14}
C.bf0.prototype={
$1(d){return" "+J.ai5(this.a.gyb()?new A.a0(d,A.bUz(),A.J(d).i("a0<1,h>")):d," ")+" "},
$S:205}
C.bf_.prototype={
$2(d,e){var w=D.e.aH(e.b,d.b)
return w!==0?w:e.a.e.aH(0,d.a.e)},
$S:z+9}
C.beG.prototype={
$1(d){var w
if(d.c===this.a){w=this.b
w=(w==null||A.n0(d)===w)&&A.d8(d.a)!=null}else w=!1
return w},
$S:7}
C.bb1.prototype={
$1(d){return d.a===this.a},
$S:11}
C.baO.prototype={
$1(d){return D.d.n(this.a," "+d+" ")},
$S:8}
C.bhS.prototype={
$1(d){var w=this.a,v=d.a,u=v[4]
v=v[0]
return w.Y(u,!0)!=null||w.W(v,!0)!=null},
$S:868}
C.bdu.prototype={
$1(d){return d.c===this.a&&d.h9(new A.ak(Date.now(),0,!1))!==D.dK},
$S:7}
C.bdv.prototype={
$1(d){return A.n0(d)===this.a},
$S:7}
C.bdC.prototype={
$1(d){var w=A.a7("kh\xe1ch s\u1ea1n|hotel",!1,!1,!1)
return w.b.test(d.b)},
$S:7}
C.bdw.prototype={
$1(d){return D.d.n(d.b.toLowerCase(),"homestay")},
$S:7}
C.bdx.prototype={
$1(d){return!this.a.$1(d)},
$S:7}
C.bdy.prototype={
$1(d){return D.d.n(d.b,"\u0110\u1ea3o B\xe9")},
$S:7}
C.bdz.prototype={
$1(d){return C.bvO(d,this.a.a[3])},
$S:7}
C.bdA.prototype={
$1(d){return C.bPe(d,this.a)},
$S:7}
C.bdB.prototype={
$1(d){var w=d.x
if(w.length!==0&&!D.d.a7(w,"[")){w=d.gKs()
if(w==null)w=0
w=w<=this.a}else w=!0
return w},
$S:7}
C.bg7.prototype={
$2(d,e){var w,v,u,t
if(this.a||this.b){w=A.ahe(d,e)
if(w!==0)return w}v=d.f
v=v.length!==0&&!D.d.a7(v,"[")?0:1
u=e.f
t=v-(u.length!==0&&!D.d.a7(u,"[")?0:1)
if(t!==0)v=t
else{v=this.c
u=v.h(0,d.a)
u.toString
v=v.h(0,e.a)
v.toString
v=u-v}return v},
$S:63}
C.bg8.prototype={
$1(d){var w=d.x
return w.length!==0&&!D.d.a7(w,"[")},
$S:7}
C.bg9.prototype={
$1(d){var w=d.x
return!(w.length!==0&&!D.d.a7(w,"["))},
$S:7}
C.bga.prototype={
$1(d){var w=d.x
return w.length!==0&&!D.d.a7(w,"[")},
$S:7}
C.bgb.prototype={
$1(d){var w=d.x
return w.length!==0&&!D.d.a7(w,"[")},
$S:7}
C.bgc.prototype={
$1(d){return d.b},
$S:78}
C.bgd.prototype={
$2(d,e){return d<e?d:e},
$S:42}
C.bge.prototype={
$1(d){return d.a},
$S:78}
C.bgf.prototype={
$2(d,e){return d>e?d:e},
$S:42}
C.bgh.prototype={
$1(d){return A.j7(""+d,A.a7("\\B(?=(\\d{3})+$)",!0,!1,!1),new C.bgi(),null)},
$S:71}
C.bgi.prototype={
$1(d){return"."},
$S:16}
C.bgg.prototype={
$1(d){return C.bvF(d,this.a.a!=null)},
$S:39}
C.bhJ.prototype={
$1(d){var w
if(d.c===this.a){w=d.f
w=w.length!==0&&!D.d.a7(w,"[")
w=w===this.b&&d.h9(new A.ak(Date.now(),0,!1))!==D.dK}else w=!1
return w},
$S:7}
C.bhK.prototype={
$1(d){return C.bvF(d,!0)},
$S:39}
C.bdP.prototype={
$1(d){var w=d.f
if(!(w.length!==0&&!D.d.a7(w,"["))){w=d.y
w=w.length!==0&&!D.d.a7(w,"[")||d.h9(new A.ak(Date.now(),0,!1))!=null}else w=!0
return w},
$S:7}
C.bg1.prototype={
$1(d){return d.length!==0},
$S:8}
C.bg2.prototype={
$1(d){return!$.bB1().n(0,d)},
$S:8}
C.bg3.prototype={
$1(d){var w,v=d.a
if(C.bvO(this.a,v[3])){w="C\xf3, n\u01a1i n\xe0y ghi l\xe0 "+v[1]+"."
v="Yes, it is listed "+v[2]+"."
v=$.d().a===D.b?v:w}else{w="App ch\u01b0a ghi n\u01a1i n\xe0y "+v[1]+", b\u1ea1n g\u1ecdi h\u1ecfi gi\xfap nh\xe9."
v="The app does not say if it is "+v[2]+", so please ask them."
v=$.d().a===D.b?v:w}return v},
$S:869}
C.bg4.prototype={
$1(d){return d.a},
$S:197}
C.bg5.prototype={
$1(d){return!d.a},
$S:197}
C.bg6.prototype={
$1(d){return"\u2022 "+d.b},
$S:871}
C.bdZ.prototype={
$3(d,e,f){var w=this.a,v=w.Y(e,!0)
if(v==null)v=$.d().a===D.b?w.W(f,!0):null
if(v!=null)this.b.push(new A.c(d,v))},
$S:872}
C.bdW.prototype={
$2(d,e){return e.b.c-d.b.c},
$S:873}
C.bdX.prototype={
$1(d){return d.a===this.a.a},
$S:z+2}
C.bdY.prototype={
$2(d,e){return d.d-e.d},
$S:z+10}
C.bbe.prototype={
$1(d){return d.a==="sight_cang"},
$S:11}
C.bh4.prototype={
$1(d){return d.a===this.a.a},
$S:11}
C.bh7.prototype={
$1(d){var w,v=A.bsK(this.a),u=A.cy(new A.C(v,new C.bh8(d),A.J(v).i("C<1>")))
$label0$0:{v=null
if(u!=null){v=u.b
w=u.c
v=D.c.L(A.a(($.d().a===D.b?w:v).split("\n"),x.s),"\n\n")
break $label0$0}break $label0$0}return v},
$S:874}
C.bh8.prototype={
$1(d){return d.a===this.a},
$S:875}
C.bh6.prototype={
$1(d){return d[0].toLowerCase()+D.d.bT(d,1)},
$S:20}
C.bh2.prototype={
$1(d){return new A.a0(d,new C.bh3(),A.J(d).i("a0<1,h>")).L(0,"\n")},
$S:205}
C.bh3.prototype={
$1(d){return"\u2022 "+d},
$S:20}
C.bh9.prototype={
$2(d,e){var w=this.a,v="M\xecnh ch\u01b0a c\xf3 "+d+" c\u1ee7a "+w+"."
w="I do not have "+e+" for "+w+" yet."
return $.d().a===D.b?w:v},
$S:171}
C.bh5.prototype={
$1(d){var w=A.a7("h\u1ecfi|ask",!1,!1,!1)
return w.b.test(d)},
$S:8}
C.bb_.prototype={
$2(d,e){return D.e.aH(d.b,e.b)},
$S:108}
C.bd6.prototype={
$1(d){return d.b===this.a},
$S:876}
C.bd7.prototype={
$1(d){var w
if(!B.aST.n(0,d)){w=this.a
w=w.Y(d,!1)!=null||w.W(d,!0)!=null}else w=!1
return w},
$S:8}
C.bd8.prototype={
$1(d){var w=this.a
w=w==null?null:w.b
return d.a===w},
$S:11}
C.bd9.prototype={
$1(d){return"\u2022 "+d.b+": "+A.aW(d.a)},
$S:195}
C.bda.prototype={
$1(d){return"\u2022 "+d.b+": "+A.aW(d.a)},
$S:195}
C.bgy.prototype={
$1(d){return d.a===this.a.ge0().h(0,"point")},
$S:11}
C.bbm.prototype={
$1(d){var w,v=this.a
$label0$0:{if(v>=4&&v<=8){w="M\xf9a h\xe8 du l\u1ecbch"
break $label0$0}if(v>=9&&v<=11){w="M\xf9a gi\xf3"
break $label0$0}w="M\xf9a bi\u1ec3n \u0111\u1ed9ng"
break $label0$0}return d.a===w},
$S:z+5}
C.bgC.prototype={
$1(d){return d!=="may"&&d!=="march"&&this.a.W(d,!0)!=null},
$S:8}
C.bgD.prototype={
$1(d){return d[0].toUpperCase()+D.d.bT(d,1)},
$S:20}
C.akK.prototype={
$0(){var w=0,v=A.w(x.h),u
var $async$$0=A.x(function(d,e){if(d===1)return A.t(e,v)
while(true)switch(w){case 0:w=3
return A.l(A.zP(),$async$$0)
case 3:u=e.a
w=1
break
case 1:return A.u(u,v)}})
return A.v($async$$0,v)},
$S:878}
C.akG.prototype={
$1(d){var w=d.b
return w!=null&&w.Q!==D.dF},
$S:z+2}
C.akH.prototype={
$1(d){return d.a===B.fu},
$S:z+1}
C.akJ.prototype={
$1(d){var w
if(this.a!=null){w=this.b
w=w==null?null:w.a
w=!(d.a==="sight_daobe"&&w!==B.qo||d.b==null||w==null||B.aU_.n(0,w))}else w=!0
return w},
$S:z+2}
C.aky.prototype={
$1(d){return d.aht(this.a)},
$S:z+6}
C.akz.prototype={
$1(d){var w=d.XQ(this.a,!0)
return d.c===B.er?Math.min(w,2):w},
$S:z+6}
C.akE.prototype={
$1(d){return D.c.b7(this.a.x,new C.akF(d))},
$S:z+12}
C.akF.prototype={
$1(d){return d.a===this.a},
$S:z+1}
C.akB.prototype={
$1(d){return this.a||!C.boz(d.b)},
$S:z+13}
C.akC.prototype={
$1(d){var w=d.a
return w===B.eY||w===B.eX},
$S:z+1}
C.akD.prototype={
$1(d){return d.a===B.bV},
$S:z+1}
C.akI.prototype={
$1(d){return d.a!=="sight_cang"},
$S:z+2}
C.akA.prototype={
$1(d){var w=this.a
return d.c!=w.c&&d.a!==w.a},
$S:z+14}
C.akM.prototype={
$0(){var w,v,u=this,t=u.b
if(t.length!==0&&D.c.gZ(t).c)t.pop()
w=u.a
v=!0
if(u.c===w.w)if(w.d.length===0){v=w.c
v===$&&A.b()
v=u.d!==v}if(v)return
w.b=u.e
D.c.u(w.d,t)
t=u.f
w.f=t==null||t.length===0?null:t
w.T()},
$S:0}
C.bh0.prototype={
$1(d){return d.d!==this.a.a},
$S:z+16}
C.bha.prototype={
$1(d){return D.c.b7(d,new C.bhb(this.a))},
$S:77}
C.bhb.prototype={
$1(d){return D.d.n(this.a," "+d+" ")},
$S:8}
C.bbx.prototype={
$1(d){var w=d.gKs()
if(w==null)w=this.a+1
return w<=this.a},
$S:7}
C.bby.prototype={
$1(d){var w=d.x
return!(w.length!==0&&!D.d.a7(w,"["))},
$S:7}
C.bbz.prototype={
$1(d){var w,v,u=A.aW(d.b),t=A.aW(d.d),s=d.x
if(s.length!==0&&!D.d.a7(s,"["))s=A.kc(s)
else s=$.d().a===D.b?"Price unavailable":"Ch\u01b0a c\xf3 th\xf4ng tin gi\xe1"
w=d.f
if(w.length!==0&&!D.d.a7(w,"["))w=", "+($.d().a===D.b?"phone":"\u0110T")+" "+w
else w=""
if(d.h9(new A.ak(Date.now(),0,!1))===D.ic){v=d.h9(new A.ak(Date.now(),0,!1))
v.toString
v=". "+A.GU(v,"stay")}else v=""
return"\u2022 "+u+" ("+t+")\n  "+s+w+v},
$S:39}
C.baS.prototype={
$1(d){var w
if(this.a){w=d.c
w=w==="sight"||w==="service"}else w=!0
return w},
$S:11}
C.baT.prototype={
$1(d){return C.bvQ(d).b7(0,new C.baR(this.a))},
$S:11}
C.baR.prototype={
$1(d){return D.d.n(this.a," "+d+" ")},
$S:8}
C.baU.prototype={
$2(d,e){return D.e.aH(d.b,e.b)},
$S:108}
C.baV.prototype={
$1(d){var w
if(d.c==="eat"){w=d.f
w=w.length!==0&&!D.d.a7(w,"[")&&d.h9(new A.ak(Date.now(),0,!1))!==D.dK}else w=!1
return w},
$S:7}
C.baW.prototype={
$1(d){return"\u2022 "+d.a.gdm()+": "+A.i6(d.b)},
$S:217}
C.baX.prototype={
$1(d){var w=A.aW(d.b),v=A.aW(d.d),u=$.d().a===D.b?"phone":"\u0110T"
return"\u2022 "+w+" ("+v+"), "+u+" "+d.f},
$S:39}
C.baY.prototype={
$2(d,e){return D.e.aH(d.b,e.b)},
$S:108}
C.baZ.prototype={
$1(d){return"\u2022 "+d.a.gdm()+": "+A.i6(d.b)},
$S:217}
C.aK9.prototype={
$1(d){var w,v,u,t,s,r,q
for(w=this.a,v=w.length,u=0;u<v;){t=A.cy(d.wl(0,w,u))
if(t==null)return null
s=t.b
r=s[1]
r.toString
q=A.h4(r,null)
if(q==null){r=B.oP.h(0,r)
r.toString}else r=q
if(r===1){r=$.bzZ()
q=D.d.S(w,0,s.index+1)
r=r.b.test(q)}else r=!1
if(!r)return t
u=s.index+1}return null},
$S:880}
C.bbG.prototype={
$2(d,e){return d.a-e.a},
$S:z+17}
C.bbH.prototype={
$1(d){return d.b===B.j2},
$S:z+18}
C.bhd.prototype={
$5$asked$on$price(d,e,f,g,h){var w,v,u,t,s=this,r=s.b,q=D.c.nc(r,new C.bhe(d))
if(q>=0){w=r[q].aVs(e)
v=r[q]
u=v.c||h
t=v.d||f
v=v.f
r[q]=w.aP_(t,u,v==null?g:v)}else{w=h||s.a.a
r.push(new C.lR(d,e,w,f||s.a.a,!1,g))
s.a.a=!1}},
$4$asked$price(d,e,f,g){return this.$5$asked$on$price(d,e,f,null,g)},
$S:z+19}
C.bhe.prototype={
$1(d){return d.a===this.a},
$S:z+1}
C.bhf.prototype={
$1(d){var w=d.a
return w===B.bV||w===B.cu},
$S:z+1}
C.bhg.prototype={
$1(d){var w=d.a
return w===B.bV||w===B.cu},
$S:z+1}
C.bhh.prototype={
$1(d){var w=d.a
return w==="sight_daobe"||w==="sight_cang"},
$S:z+2}
C.bhi.prototype={
$1(d){var w=d.a
return w!==B.lg&&w!==B.j3&&w!==B.eX},
$S:z+1}
C.aB8.prototype={
$1(d){return A.fg(d)!==d},
$S:8}
C.aB9.prototype={
$1(d){return d.b!==this.a.c[d.a]},
$S:297}
C.bd5.prototype={
$2(d,e){return d<e?d:e},
$S:42}
C.bdM.prototype={
$0(){this.a.a=!0
return this.b.a},
$S:38}
C.aQ6.prototype={
$0(){},
$S:0}
C.aQ8.prototype={
$1(d){var w=this.a,v=$.am.aD$.x.h(0,w.w),u=w.c
if(u==null)return
if(v==null||v.e==null)return w.a5V()
if(!this.b){w=A.bC(u,D.fM)
w=w==null?null:w.ax
w=w===!0}else w=!0
A.N6(v,0,D.hG,D.eg,w?D.W:D.cE)},
$S:3}
C.aQ7.prototype={
$1(d){var w=this.a.e,v=w.f
if(v.length!==0){v=D.c.gbS(v).Q
v.toString
w.jH(v,D.eg,D.cE)}},
$S:3}
C.aQa.prototype={
$0(){var w=this.a,v=A.ac(w).c
v===$&&A.b()
if(v.eE()){w=A.ac(w).c
w===$&&A.b()
w.bc(null)
w=null}else w=A.ac(w).dN("/home",null)
return w},
$S:0}
C.aQb.prototype={
$1(d){return d.c},
$S:z+21}
C.aQ9.prototype={
$0(){return this.a.R6(this.b)},
$S:0}
C.aQ5.prototype={
$0(){var w=this.a
return w.R6(w.d.a.a)},
$S:0}
C.b7L.prototype={
$2(d,e){return A.a4(A.a_t(3,new C.b7K(this.a),!0,x.j),D.n,D.f,D.a_,0)},
$S:881}
C.b7K.prototype={
$1(d){var w,v=null,u=this.a.d
u===$&&A.b()
u=u.x
u===$&&A.b()
w=D.e.cd(D.e.a_(u-d*0.2,1),0,1)
u=D.e.cd(w<0.5?w*2:(1-w)*2,0,1)
return new A.P(D.zw,A.D6(A.a8(v,v,D.l,v,v,new A.as(D.x,v,v,A.aT(4),v,v,D.w),v,7,v,v,v,v,v,7),0.3+0.7*u),v)},
$S:882}
C.aCJ.prototype={
$1(d){return B.N9.n(0,d.b)},
$S:883}
C.aCK.prototype={
$0(){return I.bxK(this.a,this.b)},
$S:0}
C.aCL.prototype={
$0(){return A.lL(this.a,this.b.b)},
$S:0}
C.bao.prototype={
$1(d){var w=d.h(0,0)
w.toString
return A.bv(w," ","\xa0")},
$S:16}
C.bap.prototype={
$1(d){return A.j(d.h(0,1))+"\xa0/\xa0"},
$S:16};(function aliases(){var w=C.Vv.prototype
w.anS=w.l})();(function installTearOffs(){var w=a._static_0,v=a._static_1,u=a.installStaticTearOff,t=a._instance_1u,s=a._instance_0u
w(C,"bSr","bGp",22)
v(C,"bQJ","bNY",0)
v(C,"bQK","bSs",0)
v(C,"blZ","bT6",23)
u(C,"bwG",0,null,["$4$loadFerry$loadNews$loadWeather$now","$0"],["boy",function(){return C.boy(null,null,null,A.mW())}],24,0)
t(C.Bj.prototype,"gar2","ar3",11)
var r
s(r=C.Ia.prototype,"gcN","l",3)
s(r,"ga3B","Gx",15)
s(r=C.Pw.prototype,"ga_I","ar1",3)
t(r,"gaI8","R6",20)
s(r,"gaCD","aCE",3)})();(function inheritance(){var w=a.mixinHard,v=a.inheritMany,u=a.inherit
v(A.iF,[C.bfc,C.bhu,C.bhs,C.bht,C.bhv,C.bhq,C.bhr,C.baa,C.bab,C.bb0,C.bcO,C.bcP,C.bcQ,C.bav,C.bbI,C.bbn,C.bbo,C.bhB,C.bhC,C.bhQ,C.bdj,C.bdk,C.bbE,C.bdl,C.bdn,C.bef,C.beg,C.ba7,C.ba6,C.b9b,C.b9u,C.b9v,C.b9x,C.b96,C.b9y,C.b9z,C.b9c,C.b94,C.b95,C.b9d,C.b93,C.b9e,C.b9h,C.b9i,C.bev,C.bc8,C.bbP,C.bbN,C.bc6,C.bf0,C.beG,C.bb1,C.baO,C.bhS,C.bdu,C.bdv,C.bdC,C.bdw,C.bdx,C.bdy,C.bdz,C.bdA,C.bdB,C.bg8,C.bg9,C.bga,C.bgb,C.bgc,C.bge,C.bgh,C.bgi,C.bgg,C.bhJ,C.bhK,C.bdP,C.bg1,C.bg2,C.bg3,C.bg4,C.bg5,C.bg6,C.bdZ,C.bdX,C.bbe,C.bh4,C.bh7,C.bh8,C.bh6,C.bh2,C.bh3,C.bh5,C.bd6,C.bd7,C.bd8,C.bd9,C.bda,C.bgy,C.bbm,C.bgC,C.bgD,C.akG,C.akH,C.akJ,C.aky,C.akz,C.akE,C.akF,C.akB,C.akC,C.akD,C.akI,C.akA,C.bh0,C.bha,C.bhb,C.bbx,C.bby,C.bbz,C.baS,C.baT,C.baR,C.baV,C.baW,C.baX,C.baZ,C.aK9,C.bbH,C.bhd,C.bhe,C.bhf,C.bhg,C.bhh,C.bhi,C.aB8,C.aB9,C.aQ8,C.aQ7,C.aQb,C.b7K,C.aCJ,C.bao,C.bap])
v(A.B,[C.jM,C.hX,C.kI,C.akw,C.dK,C.kw,C.bF,C.q2,C.Bj,C.mF,C.lR,C.nC])
v(A.lU,[C.asR,C.b99,C.b9a,C.b9m,C.b9t,C.b9w,C.b9f,C.b9g,C.bbO,C.bbQ,C.bc0,C.bc1,C.bc2,C.bc3,C.bc4,C.bc5,C.bc7,C.bbR,C.bbS,C.bbT,C.bbU,C.bbV,C.bbW,C.bbX,C.bbY,C.bbZ,C.bc_,C.akK,C.akM,C.bdM,C.aQ6,C.aQa,C.aQ9,C.aQ5,C.aCK,C.aCL])
v(A.lV,[C.bhI,C.bbw,C.bau,C.bbF,C.bdm,C.bdo,C.akx,C.bf_,C.bg7,C.bgd,C.bgf,C.bdW,C.bdY,C.bh9,C.bb_,C.baU,C.baY,C.bbG,C.bd5,C.b7L])
v(A.pr,[C.kq,C.no,C.ib,C.f7])
u(C.Ia,A.hP)
v(A.Q,[C.wH,C.Ug])
v(A.U,[C.Pw,C.Vv])
u(C.afg,C.Vv)
v(A.V,[C.B9,C.a2i,C.Al])
w(C.Vv,A.i_)})()
A.t3(b.typeUniverse,JSON.parse('{"Ia":{"aj":[]},"wH":{"Q":[],"e":[]},"Ug":{"Q":[],"e":[]},"Pw":{"U":["wH"]},"afg":{"U":["Ug"]},"Al":{"V":[],"e":[]},"B9":{"V":[],"e":[]},"a2i":{"V":[],"e":[]}}'))
var y={f:"C\xf3 n\u0103m ng\xe0y l\u1ec5 d\u1eddi v\xe0i h\xf4m, n\xean h\u1ecfi tr\u01b0\u1edbc khi \u0111\u1eb7t v\xe9.",O:"C\xf3. Ch\u1ea1y xe m\xe1y ph\u1ea3i c\xf3 gi\u1ea5y ph\xe9p l\xe1i xe h\u1ee3p v\u1edbi lo\u1ea1i xe v\xe0 \u0111\u1ed9i m\u0169 b\u1ea3o hi\u1ec3m. \u0110\xe3 u\u1ed1ng r\u01b0\u1ee3u bia th\xec kh\xf4ng l\xe1i.\n\nKh\xf4ng c\xf3 b\u1eb1ng th\xec \u0111i xe \u0111i\u1ec7n c\xf3 t\xe0i x\u1ebf, ho\u1eb7c xe \xf4m \u1edf c\u1ed5ng c\u1ea3ng.",T:"C\u1ea3ng Sa K\u1ef3 \u0111ang b\xe1o kh\xf4ng xu\u1ea5t t\xe0u. Ca n\xf4 sang \u0110\u1ea3o B\xe9 c\xf3 th\u1ec3 c\u0169ng ngh\u1ec9, b\u1ea1n h\u1ecfi \u1edf b\u1ebfn tr\u01b0\u1edbc.",J:"C\u1ea7n ki\u1ec3m tra l\u1ea1i v\u1edbi c\u1ea3ng Sa K\u1ef3 tr\u01b0\u1edbc khi \u0111i: 0255 3626 431.",b:"I do not have information about this yet. Try asking about ferry times, sights, food, stays, rentals, tours or emergency numbers.",L:"I only know the titles, not the articles. The pages are in Vietnamese.",D:"M\xecnh ch\u01b0a c\xf3 th\xf4ng tin v\u1ec1 c\xe2u h\u1ecfi n\xe0y. B\u1ea1n th\u1eed h\u1ecfi v\u1ec1 l\u1ecbch t\xe0u, \u0111i\u1ec3m \u0111\u1ebfn, qu\xe1n \u0103n, ch\u1ed7 \u1edf, thu\xea xe, tour ho\u1eb7c s\u1ed1 kh\u1ea9n c\u1ea5p.",t:"M\xecnh ch\u1ec9 bi\u1ebft t\xean b\xe0i, ch\u01b0a \u0111\u1ecdc n\u1ed9i dung. B\u1ea5m n\xfat \u0111\u1ec3 xem b\xe0i g\u1ed1c.",n:"Please check with Sa K\u1ef3 port before you travel: 0255 3626 431.",V:"Prices are a guide, please call to check first.",m:"Sa K\u1ef3 port says there are no ferries now. The boat to \u0110\u1ea3o B\xe9 may have stopped too, so ask at the pier first.",Q:"Some years the dates move by a few days, so ask before you buy tickets.",u:"an to\xe0n|say s\xf3ng|\xe1o phao|nguy hi\u1ec3m|s\u1ed1t|b\u1ecb \u1ed1m|b\u1ecb \u0111au|\u0111au b\u1ee5ng|\u0111au \u0111\u1ea7u|b\u1ecb th\u01b0\u01a1ng|ng\u1ed9 \u0111\u1ed9c",g:"b\u1eb1ng g\xec|c\xe1ch n\xe0o|ki\u1ec3u g\xec|\u0111i ki\u1ec3u g\xec|\u0111i th\u1ebf n\xe0o|\u0111i nh\u01b0 th\u1ebf n\xe0o|\u0111i sao|l\xe0m sao|\u0111\u01b0\u1eddng \u0111i|ph\u01b0\u01a1ng ti\u1ec7n|ph\u01b0\u01a1ng ti\u1ec7n g\xec|di chuy\u1ec3n|t\u1eeb \u0111\xe2u|b\u1ebfn n\xe0o|c\u1ea3ng n\xe0o|\u0111i t\u1eeb|\u1edf \u0111\xe2u",G:"festival|festivals|event|events|ceremony|ceremonies",E:"gi\xe1|gi\xe1 v\xe9|bao nhi\xeau ti\u1ec1n|nhi\xeau ti\u1ec1n|m\u1ea5y ti\u1ec1n|bao nhi\xeau|chi ph\xed|ti\u1ec1n v\xe9|t\u1ed1n|h\u1ebft bao nhi\xeau|gi\xe1 c\u1ea3|nhi\xeau",y:"how do i get|how to get|how can i get|get to|get there|how do we get|leave from|where from|from where|which pier|where",I:"how much|price|prices|cost|costs|fare|fares|rate|rates",N:"how|what|when|where|which|can|could|is|are|do|does|should|find|recommend|any",R:"khao le|hoang sa ceremony|hoang sa festival|hoang sa soldiers",v:"khao l\u1ec1|khao l\u1ec1 th\u1ebf l\xednh|l\u1ec5 khao l\u1ec1|l\u1ec5 ho\xe0ng sa|l\xednh ho\xe0ng sa",l:"khi n\xe0o|ng\xe0y n\xe0o|ng\xe0y m\u1ea5y|ng\xe0y bao nhi\xeau|bao gi\u1edd|m\u1ea5y h\xf4m n\u1eefa|m\u1ea5y ng\xe0y n\u1eefa|bao nhi\xeau ng\xe0y n\u1eefa|c\xf2n bao nhi\xeau ng\xe0y|c\xf2n m\u1ea5y ng\xe0y|bao l\xe2u n\u1eefa|r\u01a1i v\xe0o|th\xe1ng m\u1ea5y|th\xe1ng n\xe0o|h\xf4m n\xe0o|ng\xe0y d\u01b0\u01a1ng|d\u01b0\u01a1ng l\u1ecbch|l\xe0 ng\xe0y|m\xf9ng m\u1ea5y|l\xfac n\xe0o|th\u1ee9 m\u1ea5y|m\u1ea5y d\u01b0\u01a1ng",Z:"kh\xf4ng|\u0111\u01b0\u1ee3c kh\xf4ng|bao nhi\xeau|\u0111\xe2u|t\u1eeb \u0111\xe2u|\u1edf \u0111\xe2u|m\u1ea5y gi\u1edd|m\u1ea5y|th\u1ebf n\xe0o|nh\u01b0 th\u1ebf n\xe0o|ra sao|bao l\xe2u|bao xa|b\u1eb1ng g\xec|c\xe1ch n\xe0o|ki\u1ec3u g\xec|g\xec|n\xe0o|sao|khi n\xe0o|c\xf3 n\xean|n\xean|ch\u1ec9|h\u1ecfi|g\u1ee3i \xfd|t\xecm",A:"safe|safety|seasick|life jacket|dangerous|fever|sick|hurt|injured",c:"when|what day|what date|which day|which date|which month|date|dates|how many days|how long until|january|february|solar"}
var x=(function rtii(){var w=A.a5
return{Y:w("lR"),y:w("q2"),w:w("bs<h,h>"),I:w("bs<h,k>"),M:w("ey<h>"),q:w("b1<B?>"),O:w("q<lR>"),_:w("q<q2>"),G:w("q<os>"),o:w("q<jC>"),i:w("q<kw>"),K:w("q<xn>"),V:w("q<nl>"),b:w("q<dK>"),R:w("q<L<k>>"),m:w("q<f7>"),a:w("q<jM>"),x:w("q<c5>"),t:w("q<nC>"),v:w("q<+(b8,G)>"),bJ:w("q<+item,score(jM,G)>"),c:w("q<+(h,+at,count,length(k,k,k))>"),n:w("q<+label,phone(h,h)>"),A:w("q<+(o,h)>"),d9:w("q<+after,part(k,nC)>"),C:w("q<+after,section(k,hX)>"),ct:w("q<+(k,f7)>"),aN:w("q<+at,feast,year(ak,+en,from,key,keyEn,month,to,vi(h,k,h,h,k,k,h),k)>"),u:w("q<+plain,weight,word(o,G,h)>"),cX:w("q<+length,plain,words(k,L<h>,L<h>)>"),d:w("q<+en,label,labelEn,text,vi(h,h,h,h,h)>"),P:w("q<+en,from,key,keyEn,month,to,vi(h,k,h,h,k,k,h)>"),af:w("q<bF>"),E:w("q<hX>"),r:w("q<bt>"),s:w("q<h>"),p:w("q<e>"),bN:w("q<Al>"),X:w("q<k>"),T:w("q<+high,low(k,k)?>"),cm:w("q<h?>"),l:w("dK"),cl:w("bf<U<Q>>"),cS:w("ba"),z:w("L<jM>"),W:w("L<B?>"),B:w("b8"),f:w("aH<@,@>"),cc:w("aH<B?,B?>"),bY:w("a0<hD,h>"),c4:w("a0<+en,label,labelEn,text,vi(h,h,h,h,h),h>"),cz:w("im"),Q:w("f7"),F:w("jM"),g:w("iU<+high,low(k,k)>"),J:w("c5"),ac:w("+(b8,G)"),bb:w("+label,phone(h,h)"),as:w("+(o,h)"),e:w("r7"),D:w("bF"),c9:w("hX"),k:w("jm"),N:w("h"),au:w("C<kw>"),cn:w("C<c5>"),a5:w("C<+(o,h)>"),d4:w("C<hX>"),L:w("C<bt>"),U:w("C<h>"),j:w("e"),cu:w("Al"),cB:w("mP"),az:w("ft<kI>"),aQ:w("ft<h>"),cb:w("G"),S:w("k"),bd:w("lk?"),Z:w("bF?"),h:w("pj?"),H:w("~")}})();(function constants(){var w=a.makeConstList
B.xa=new C.ib(0,"size")
B.xb=new C.ib(1,"history")
B.ml=new C.ib(10,"way")
B.i9=new C.ib(11,"far")
B.qo=new C.ib(12,"swim")
B.qp=new C.ib(13,"road")
B.xc=new C.ib(2,"legend")
B.xd=new C.ib(3,"nature")
B.qq=new C.ib(4,"see")
B.xe=new C.ib(5,"when")
B.qr=new C.ib(6,"open")
B.mm=new C.ib(7,"fee")
B.qs=new C.ib(8,"climb")
B.qt=new C.ib(9,"where")
B.xg=new C.B9(28,null)
B.QT=new C.B9(32,null)
B.QU=new C.B9(64,null)
B.jg=new A.b2(18,18)
B.xp=new A.cW(D.f_,B.jg,B.jg,B.jg)
B.Sg=new A.cW(B.jg,B.jg,B.jg,D.f_)
B.SZ=new A.as(D.m,null,null,B.Sg,null,null,D.w)
B.Vd=new C.wH(null)
B.YL=new A.N(0,0,0,3)
B.ZG=new A.N(16,0,0,0)
B.ZS=new A.N(16,16,16,8)
B.a_q=new A.N(40,0,0,12)
B.b6k=new A.p(!0,D.m,null,null,null,null,14.5,null,null,null,null,null,1.5,null,null,null,null,null,null,null,null,null,null,null,null,null)
B.b8Y=new A.ah("\u2022",null,B.b6k,null,null,null,null,null,null,null,null)
B.b_e=new A.bL(16,null,B.b8Y,null)
B.a0I=new A.f6(!0,B.b_e,null)
B.ax=new C.kq(0,"times")
B.zW=new C.kq(1,"price")
B.a0W=new C.kq(10,"parking")
B.zX=new C.kq(11,"missed")
B.zY=new C.kq(2,"ride")
B.a0X=new C.kq(3,"ticket")
B.a0Y=new C.kq(4,"change")
B.a0Z=new C.kq(5,"luggage")
B.a1_=new C.kq(6,"pets")
B.a10=new C.kq(7,"kids")
B.a11=new C.kq(8,"early")
B.t1=new C.kq(9,"access")
B.AF=new A.a6(57421,"Lucide","lucide_icons_flutter",!1)
B.a3j=new A.a6(58610,"Lucide","lucide_icons_flutter",!1)
B.a4z=new A.ar(B.a3j,20,D.j,null,null)
B.a3k=new A.a6(58380,"Lucide","lucide_icons_flutter",!1)
B.a4T=new A.ar(B.a3k,21,null,null,null)
B.a6E=new A.CA(!1,!0,null)
B.a7F=A.a(w(["What should I pack?","Ch\xf9a Hang"]),x.s)
B.tX=A.a(w(["Where can I buy garlic?","What should I buy to take home?"]),x.s)
B.a7D=A.a(w(["\u0110\u1ea3o r\u1ed9ng bao nhi\xeau?","L\xfd S\u01a1n \u1edf \u0111\xe2u?"]),x.s)
B.a7G=A.a(w(["How do I get to \u0110\u1ea3o B\xe9?","Cheapest room","Weather today"]),x.s)
B.a8b=A.a(w(["Ch\xf9a Hang","Ho\xe0ng Sa fleet"]),x.s)
B.Bh=A.a(w(["What should I see on the island?","Where can I rent a motorbike?"]),x.s)
B.a8h=A.a(w(["Answer in English"]),x.s)
B.Bi=A.a(w(["Where is the hospital?","What should I pack?"]),x.s)
B.a8J=A.a(w(["Cheapest room"]),x.s)
B.a8M=A.a(w(["How do I buy a ferry ticket?","Luggage on the ferry"]),x.s)
B.Bk=A.a(w(["App c\xf3 theo d\xf5i v\u1ecb tr\xed kh\xf4ng?","C\xe1ch d\xf9ng app"]),x.s)
B.a99=A.a(w(["Places to stay","What should I pack?"]),x.s)
B.tY=A.a(w(["S\u1eafp t\u1edbi c\xf3 l\u1ec5 h\u1ed9i g\xec?","L\u1ecbch t\xe0u h\xf4m nay"]),x.s)
B.a9m=A.a(w(["Qu\xe1n \u0103n tr\xean \u0110\u1ea3o L\u1edbn","N\xean th\u1eed m\xf3n g\xec?"]),x.s)
B.a9u=A.a(w(["th\u1ee9 Hai","th\u1ee9 Ba","th\u1ee9 T\u01b0","th\u1ee9 N\u0103m","th\u1ee9 S\xe1u","th\u1ee9 B\u1ea3y","Ch\u1ee7 nh\u1eadt"]),x.s)
B.a9w=A.a(w(["\u0110i v\xf2ng \u0111\u1ea3o bao xa?","\u0110\u1ea3o c\xf3 bao nhi\xeau ng\u01b0\u1eddi?"]),x.s)
B.Bm=A.a(w(["/map?point=sight_cang"]),x.s)
B.a9K=A.a(w(["\u0110\xecnh l\xe0ng An V\u0129nh","\u0110i \u0111\xe2u tr\xean \u0111\u1ea3o?"]),x.s)
B.a9T=A.a(w(["T\xfd","S\u1eedu","D\u1ea7n","M\xe3o","Th\xecn","T\u1ef5","Ng\u1ecd","M\xf9i","Th\xe2n","D\u1eadu","Tu\u1ea5t","H\u1ee3i"]),x.s)
B.a9W=A.a(w(["How do I get to \u0110\u1ea3o B\xe9?"]),x.s)
B.aa6=A.a(w(["L\u1ecbch t\xe0u h\xf4m nay","C\xf3 tin g\xec m\u1edbi?","C\xe1ch d\xf9ng app"]),x.s)
B.aac=A.a(w(["\u0110\u1ea3o B\xe9 c\xf3 g\xec ch\u01a1i?","\u0110i \u0110\u1ea3o B\xe9 b\u1eb1ng g\xec?"]),x.s)
B.aae=A.a(w(["Ferry times today","How do I buy a ferry ticket?","Luggage on the ferry"]),x.s)
B.aaB=A.a(w(["M\xf9a n\xe0o \u0111\u1eb9p nh\u1ea5t?","L\u1ecbch t\xe0u h\xf4m nay"]),x.s)
B.aaE=A.a(w(["Gi\xe1 v\xe9 t\xe0u","H\xe0nh l\xfd l\xean t\xe0u","K\u1eb9t l\u1ea1i \u0111\u1ea3o th\xec sao?"]),x.s)
B.aaH=A.a(w(["Weather today","What should I pack?"]),x.s)
B.aaI=A.a(w(["Ferry times today","Where can I rent a motorbike?"]),x.s)
B.aaL=A.a(w(["ATM \u1edf \u0111\xe2u?","Tr\u1ea3 th\u1ebb \u0111\u01b0\u1ee3c kh\xf4ng?"]),x.s)
B.aaM=A.a(w(["Room prices","Ferry price"]),x.s)
B.aaZ=A.a(w(["S\u1ed1 \u0111i\u1ec7n tho\u1ea1i c\u1ea3ng","S\u1ed1 kh\u1ea9n c\u1ea5p"]),x.s)
B.tZ=A.a(w(["Upcoming festivals","Ferry times today"]),x.s)
B.ab_=A.a(w(["Seafood restaurants","What is open late?"]),x.s)
B.ab3=A.a(w(["Ho\xe0ng h\xf4n m\u1ea5y gi\u1edd?","\u0110i \u0111\xe2u tr\xean \u0111\u1ea3o?"]),x.s)
B.ab4=A.a(w(["Where is the market?","How do I know real L\xfd S\u01a1n garlic?"]),x.s)
B.abc=A.a(w(["Snorkeling","Weather today"]),x.s)
B.Bq=A.a(w(["\u0110i \u0111\xe2u tr\xean \u0111\u1ea3o?","Thu\xea xe m\xe1y \u1edf \u0111\xe2u?"]),x.s)
B.abj=A.a(w(["Ph\xf2ng r\u1ebb nh\u1ea5t"]),x.s)
B.Br=A.a(w(["\u0300","\u0301","\u0309","\u0303","\u0323"]),x.s)
B.abn=A.a(w(["How far around the island?","How many people live here?"]),x.s)
B.Bs=A.a(w(["Places to stay","Where can I rent a motorbike?"]),x.s)
B.abr=A.a(w(["\u0110i \u0110\u1ea3o B\xe9 b\u1eb1ng g\xec?","H\xf2n M\xf9 Cu"]),x.s)
B.abs=A.a(w(["K\u1eb9t l\u1ea1i \u0111\u1ea3o th\xec sao?","S\u1ed1 kh\u1ea9n c\u1ea5p"]),x.s)
B.abt=A.a(w(["X\xf3 La Well","Hang C\xe2u"]),x.s)
B.abv=A.a(w(["M\xf9a n\xe0o \u0111\u1eb9p nh\u1ea5t?","Ch\u1ed7 \u1edf tr\xean \u0111\u1ea3o"]),x.s)
B.abw=A.a(w(["Tours","Weather today"]),x.s)
B.abG=A.a(w(["Delete my account","How to use the app"]),x.s)
B.Bt=A.a(w(["What should I see on the island?","Ferry times today"]),x.s)
B.abH=A.a(w(["When is the best season?","Ferry times today"]),x.s)
B.abK=A.a(w(["Th\u1eddi ti\u1ebft h\xf4m nay","C\u1ea7n mang theo g\xec?"]),x.s)
B.abM=A.a(w(["Tour \u0110\u1ea3o B\xe9","Ch\u1ed7 \u1edf tr\xean \u0110\u1ea3o B\xe9","Th\u1eddi ti\u1ebft h\xf4m nay"]),x.s)
B.abQ=A.a(w(["C\u1ea7n mang theo g\xec?","Ch\xf9a Hang"]),x.s)
B.abR=A.a(w(["How do I get to \u0110\u1ea3o B\xe9?","Plan a 2 day trip"]),x.s)
B.abW=A.a(w(["Ch\u1ed7 \u1edf tr\xean \u0111\u1ea3o","C\u1ea7n mang theo g\xec?"]),x.s)
B.abZ=A.a(w(["S\u1ed1 kh\u1ea9n c\u1ea5p","Ch\u1ed7 \u1edf tr\xean \u0111\u1ea3o"]),x.s)
B.ac_=A.a(w(["Ferry times today"]),x.s)
B.ac9=A.a(w(["How do I get to \u0110\u1ea3o B\xe9?","Places to stay on \u0110\u1ea3o B\xe9"]),x.s)
B.acc=A.a(w(["C\xe1ch d\xf9ng app","B\u1ea1n l\xe0 ai?"]),x.s)
B.ace=A.a(w(["Th\u1eddi ti\u1ebft h\xf4m nay","S\u1eafp t\u1edbi c\xf3 l\u1ec5 h\u1ed9i g\xec?"]),x.s)
B.acr=A.a(w(["Where is the hospital?","How to use the app"]),x.s)
B.acu=A.a(w(["When is the best season?","Places to stay"]),x.s)
B.acx=A.a(w(["L\u0103ng T\xe2n","L\u1ecbch t\xe0u h\xf4m nay"]),x.s)
B.acz=A.a(w(["Emergency numbers"]),x.s)
B.acA=A.a(w(["Qu\xe1n c\xf3 g\u1ecfi t\u1ecfi","N\xean th\u1eed m\xf3n g\xec?"]),x.s)
B.Bu=A.a(w(["Places to stay","Ferry times today"]),x.s)
B.acE=A.a(w(["C\u1ea7n mang theo g\xec?","\u0110\u1ea3o c\xf3 \u0111i\u1ec7n kh\xf4ng?"]),x.s)
B.acP=A.a(w(["L\u1ecbch t\xe0u h\xf4m nay","Thu\xea xe m\xe1y \u1edf \u0111\xe2u?"]),x.s)
B.Bv=A.a(w(["Thu\xea xe m\xe1y \u1edf \u0111\xe2u?","\u0110i \u0111\xe2u tr\xean \u0111\u1ea3o?"]),x.s)
B.acS=A.a(w(["C\xf3 xe \u0111i\u1ec7n kh\xf4ng?","B\u1ec7nh vi\u1ec7n \u1edf \u0111\xe2u?"]),x.s)
B.acV=A.a(w(["Are there ATMs?","Do they accept credit cards?"]),x.s)
B.acU=A.a(w(["L\u1ec5 h\u1ed9i tr\xean \u0111\u1ea3o","\u0110\u1ed9i Ho\xe0ng Sa l\xe0 g\xec?"]),x.s)
B.ad2=A.a(w(["Electric cart","Where is the hospital?"]),x.s)
B.ad6=A.a(w(["Ai l\xe0 ng\u01b0\u1eddi khai ph\xe1 \u0111\u1ea3o?","\u0110\u1ea3o h\xecnh th\xe0nh th\u1ebf n\xe0o?"]),x.s)
B.ad9=A.a(w(["\u0110i \u0110\u1ea3o B\xe9 b\u1eb1ng g\xec?","L\xean l\u1ecbch 2 ng\xe0y 1 \u0111\xeam","T\xecm ch\u1ed7 \u1edf tr\xean \u0110\u1ea3o L\u1edbn"]),x.s)
B.ob=A.a(w(["Where is the hospital?","Emergency numbers"]),x.s)
B.adb=A.a(w(["First time on L\xfd S\u01a1n","Ferry times today"]),x.s)
B.adg=A.a(w(["Gi\xe1 ph\xf2ng","Gi\xe1 v\xe9 t\xe0u"]),x.s)
B.adi=A.a(w(["What should I pack?","Where is the hospital?"]),x.s)
B.adj=A.a(w(["Weather today","Upcoming festivals"]),x.s)
B.adr=A.a(w(["Garlic fields","Where can I buy garlic?"]),x.s)
B.adu=A.a(w(["Any news?","What can you do?"]),x.s)
B.adD=A.a(w(["C\xe1c tour c\xf3 trong app","Th\u1eddi ti\u1ebft h\xf4m nay"]),x.s)
B.adG=A.a(w(["What should I wear in a temple?","What should I pack?"]),x.s)
B.adL=A.a(w(["Th\u1eddi ti\u1ebft h\xf4m nay","K\u1eb9t l\u1ea1i \u0111\u1ea3o th\xec sao?"]),x.s)
B.adM=A.a(w(["Ch\xf9a Hang","Coffee and drinks"]),x.s)
B.oc=A.a(w(["B\u1ec7nh vi\u1ec7n \u1edf \u0111\xe2u?","S\u1ed1 kh\u1ea9n c\u1ea5p"]),x.s)
B.adT=A.a(w(["\u0110\xecnh l\xe0ng An H\u1ea3i","T\xean c\u0169 c\u1ee7a \u0111\u1ea3o"]),x.s)
B.adU=A.a(w(["C\xe1ch d\xf9ng app","S\u1ed1 kh\u1ea9n c\u1ea5p"]),x.s)
B.adZ=A.a(w(["3 ng\xe0y t\u1edbi bi\u1ec3n c\xf3 \u0111\u1ed9ng kh\xf4ng?","L\u1ecbch t\xe0u h\xf4m nay"]),x.s)
B.ae1=A.a(w(["Do foreigners need a permit?","What should I see on the island?"]),x.s)
B.ae7=A.a(w(["How to use the app","Who made this app?"]),x.s)
B.ae8=A.a(w(["Garlic fields","When is the garlic season?"]),x.s)
B.ae9=A.a(w(["Port phone number","Emergency numbers"]),x.s)
B.aea=A.a(w(["Th\u1eddi ti\u1ebft h\xf4m nay","\u0110i \u0110\u1ea3o B\xe9 b\u1eb1ng g\xec?"]),x.s)
B.BA=A.a(w(["T\u1eafm bi\u1ec3n \u1edf \u0111\xe2u?","Th\u1eddi ti\u1ebft h\xf4m nay"]),x.s)
B.aeh=A.a(w(["Temples and pagodas","What should I wear in a temple?"]),x.s)
B.BB=A.a(w(["Electric cart","Where can I rent a motorbike?"]),x.s)
B.aep=A.a(w(["Ch\xf9a Hang","Qu\xe1n n\u01b0\u1edbc"]),x.s)
B.aev=A.a(w(["\u0110i \u0110\u1ea3o B\xe9 b\u1eb1ng g\xec?","\u0110i 2 ng\xe0y n\xean \u0111i \u0111\xe2u?"]),x.s)
B.u0=A.a(w(["Qu\xe1n h\u1ea3i s\u1ea3n","N\xean th\u1eed m\xf3n g\xec?"]),x.s)
B.aeE=A.a(w(["Qu\xe1n h\u1ea3i s\u1ea3n","Ch\u1ee3 \u1edf \u0111\xe2u?"]),x.s)
B.aeF=A.a(w(["Ng\u01b0\u1eddi n\u01b0\u1edbc ngo\xe0i ra \u0111\u1ea3o c\u1ea7n g\xec?","\u0110i \u0111\xe2u tr\xean \u0111\u1ea3o?"]),x.s)
B.aeM=A.a(w(["Snorkeling","What should I buy to take home?"]),x.s)
B.aeN=A.a(w(["\u0111u\u1ed1i n\u01b0\u1edbc","drowning"]),x.s)
B.BE=A.a(w(["L\u1ecbch t\xe0u h\xf4m nay","K\u1eb9t l\u1ea1i \u0111\u1ea3o th\xec sao?"]),x.s)
B.BF=A.a(w(["Where can I swim?","Weather today"]),x.s)
B.aeQ=A.a(w(["How do I get to \u0110\u1ea3o B\xe9?","Seafood restaurants"]),x.s)
B.aeR=A.a(w(["H\xe0nh l\xfd \u0111\u01b0\u1ee3c mang bao nhi\xeau?","Mua g\xec l\xe0m qu\xe0?"]),x.s)
B.aeU=A.a(w(["Where is the market?","What should I pack?"]),x.s)
B.BG=A.a(w(["Ferry times today","What should I see on the island?","Emergency numbers"]),x.s)
B.af1=A.a(w(["M\xf9a t\u1ecfi khi n\xe0o?","L\u1ec5 h\u1ed9i tr\xean \u0111\u1ea3o"]),x.s)
B.u2=A.a(w(["Mua t\u1ecfi \u1edf \u0111\xe2u?","L\xe0m sao bi\u1ebft t\u1ecfi L\xfd S\u01a1n th\u1eadt?"]),x.s)
B.BH=A.a(w(["L\u1ecbch t\xe0u h\xf4m nay","\u0110i \u0111\xe2u tr\xean \u0111\u1ea3o?","S\u1ed1 kh\u1ea9n c\u1ea5p"]),x.s)
B.af6=A.a(w(["Thu\xea xe \u0111i\u1ec7n","S\u1ed1 kh\u1ea9n c\u1ea5p"]),x.s)
B.afd=A.a(w(["L\u1ea7n \u0111\u1ea7u \u0111\u1ebfn L\xfd S\u01a1n","L\u1ecbch t\xe0u h\xf4m nay"]),x.s)
B.BI=A.a(w(["Ferry times today","Emergency numbers"]),x.s)
B.afn=A.a(w(["weather","weather today","forecast","temperature","how hot","how cold","is it raining","will it rain","how high are the waves","wave height","windy today","is the sea calm","sea rough","sea calm","rough today","how is the sea","waves today","sea conditions","is it hot","is it cold","is it windy"]),x.s)
B.afq=A.a(w(["L\u1ecbch t\xe0u h\xf4m nay","L\u1eadp l\u1ecbch 2 ng\xe0y","\u0110i \u0111\xe2u tr\xean \u0111\u1ea3o?"]),x.s)
B.afA=A.a(w(["Ho\xe0ng h\xf4n m\u1ea5y gi\u1edd?","N\xean th\u1eed m\xf3n g\xec?"]),x.s)
B.afB=A.a(w(["sight_tovo","sight_thoiloi","sight_hangcau","sight_chuahang","sight_nhatrungbay"]),x.s)
B.afC=A.a(w(["Where can I get gas?","How far around the island?","Do I need a driving licence?"]),x.s)
B.afF=A.a(w(["Upcoming festivals","L\u0103ng T\xe2n"]),x.s)
B.afG=A.a(w(["How big is the island?","Where is L\xfd S\u01a1n?"]),x.s)
B.afH=A.a(w(["\u0110i \u0110\u1ea3o B\xe9 b\u1eb1ng g\xec?","M\xf9a n\xe0o \u0111\u1eb9p nh\u1ea5t?"]),x.s)
B.afI=A.a(w(["L\u1ecbch t\xe0u h\xf4m nay","H\xe0nh l\xfd l\xean t\xe0u"]),x.s)
B.afP=A.a(w(["C\xf3 tin g\xec m\u1edbi?","B\u1ea1n l\xe0m \u0111\u01b0\u1ee3c g\xec?"]),x.s)
B.afS=A.a(w(["X\xf3 La Well","B\xe3i Sau"]),x.s)
B.afT=A.a(w(["B\xecnh minh m\u1ea5y gi\u1edd?","\u0110i \u0111\xe2u tr\xean \u0111\u1ea3o?"]),x.s)
B.afU=A.a(w(["What time is sunset?","Weather today"]),x.s)
B.oe=A.a(w(["Seafood restaurants","What dishes should I try?"]),x.s)
B.afV=A.a(w(["Ferry times today","Luggage on the ferry"]),x.s)
B.afX=A.a(w(["\xc2m Linh T\u1ef1","\u0110\u1ed9i Ho\xe0ng Sa l\xe0 g\xec?"]),x.s)
B.ag_=A.a(w(["What if I am stuck on the island?","Emergency numbers"]),x.s)
B.ag3=A.a(w(["Will the sea be rough in the next 3 days?","Ferry times today"]),x.s)
B.ag5=A.a(w(["Emergency numbers","Where is the hospital?"]),x.s)
B.ag9=A.a(w(["Th\u1eddi ti\u1ebft h\xf4m nay","Tour \u0110\u1ea3o B\xe9"]),x.s)
B.aga=A.a(w(["Weather today","What if I am stuck on the island?"]),x.s)
B.agd=A.a(w(["\xc2m Linh T\u1ef1","Ho\xe0ng Sa fleet"]),x.s)
B.agh=A.a(w(["C\u1ea7n mang theo g\xec?","D\xf9ng app khi m\u1ea5t m\u1ea1ng?"]),x.s)
B.BK=A.a(w(["D\xf9ng app khi m\u1ea5t m\u1ea1ng","C\xe1ch d\xf9ng app"]),x.s)
B.agq=A.a(w(["Qu\xe1n h\u1ea3i s\u1ea3n","Qu\xe1n n\xe0o m\u1edf khuya?"]),x.s)
B.agr=A.a(w(["Luggage on the ferry","What should I buy to take home?"]),x.s)
B.of=A.a(w(["a\xe0\xe1\u1ea3\xe3\u1ea1","\u0103\u1eb1\u1eaf\u1eb3\u1eb5\u1eb7","\xe2\u1ea7\u1ea5\u1ea9\u1eab\u1ead","e\xe8\xe9\u1ebb\u1ebd\u1eb9","\xea\u1ec1\u1ebf\u1ec3\u1ec5\u1ec7","i\xec\xed\u1ec9\u0129\u1ecb","o\xf2\xf3\u1ecf\xf5\u1ecd","\xf4\u1ed3\u1ed1\u1ed5\u1ed7\u1ed9","\u01a1\u1edd\u1edb\u1edf\u1ee1\u1ee3","u\xf9\xfa\u1ee7\u0169\u1ee5","\u01b0\u1eeb\u1ee9\u1eed\u1eef\u1ef1","y\u1ef3\xfd\u1ef7\u1ef9\u1ef5"]),x.s)
B.aiM=A.a(w(["L\u1ecbch t\xe0u h\xf4m nay","Ch\u1ed7 \u1edf","C\u1ea3 chuy\u1ebfn h\u1ebft bao nhi\xeau ti\u1ec1n?"]),x.s)
B.aiQ=A.a(w(["How to use the app","Emergency numbers"]),x.s)
B.BM=A.a(w(["sight_cang","sight_chuahang","sight_hangcau","sight_thoiloi","sight_tovo","sight_cang"]),x.s)
B.aiU=A.a(w(["H\xf4m nay \xe2m l\u1ecbch ng\xe0y m\u1ea5y?","Ho\xe0ng h\xf4n m\u1ea5y gi\u1edd?"]),x.s)
B.aiY=A.a(w(["T\xean c\u0169 c\u1ee7a \u0111\u1ea3o","Ai l\xe0 ng\u01b0\u1eddi khai ph\xe1 \u0111\u1ea3o?"]),x.s)
B.aj3=A.a(w(["M\xf9a n\xe0o \u0111\xf4ng kh\xe1ch?","M\xf9a n\xe0o \u0111\u1eb9p nh\u1ea5t?"]),x.s)
B.aj6=A.a(w(["N\xean th\u1eed m\xf3n g\xec?","\u0110\u1eb7c s\u1ea3n n\xe0o n\xean mua?","Thu\xea xe m\xe1y \u1edf \u0111\xe2u?"]),x.s)
B.aj8=A.a(w(["Places to stay on \u0110\u1ea3o B\xe9","Cheapest room","Where can I rent a motorbike?"]),x.s)
B.ajd=A.a(w(["Seafood restaurants","Where is the market?"]),x.s)
B.aje=A.a(w(["\u0110i \u0110\u1ea3o B\xe9 b\u1eb1ng g\xec?","Ch\u1ed7 \u1edf tr\xean \u0110\u1ea3o B\xe9"]),x.s)
B.ajk=A.a(w(["How was the island formed?","What should I see on the island?"]),x.s)
B.ajm=A.a(w(["Weather today","Emergency numbers"]),x.s)
B.ajo=A.a(w(["Th\u1eddi ti\u1ebft h\xf4m nay","L\u1eb7n ng\u1eafm san h\xf4"]),x.s)
B.ajn=A.a(w(["Where is the market?","What should I buy to take home?"]),x.s)
B.ajp=A.a(w(["Ho\xe0ng h\xf4n m\u1ea5y gi\u1edd?","N\u01a1i \u1edf tr\xean \u0110\u1ea3o B\xe9"]),x.s)
B.ajq=A.a(w(["Who first settled the island?","How was the island formed?"]),x.s)
B.ajx=A.a(w(["Ch\u1ee3 \u1edf \u0111\xe2u?","C\u1ea7n mang theo g\xec?"]),x.s)
B.ajz=A.a(w(["/trip/edit"]),x.s)
B.ajA=A.a(w(["S\u1ed1 kh\u1ea9n c\u1ea5p"]),x.s)
B.BP=A.a(w(["Use the app offline","How to use the app"]),x.s)
B.ajC=A.a(w(["Ch\xf9a Hang","\u0110\u1ed9i Ho\xe0ng Sa l\xe0 g\xec?"]),x.s)
B.BR=A.a(w(["Thu\xea xe m\xe1y \u1edf \u0111\xe2u?","\u0110\u1ed5 x\u0103ng \u1edf \u0111\xe2u?"]),x.s)
B.ajV=A.a(w(["\u0110i \u0110\u1ea3o B\xe9 b\u1eb1ng g\xec?","Ph\xf2ng r\u1ebb nh\u1ea5t","Th\u1eddi ti\u1ebft h\xf4m nay"]),x.s)
B.j2=new C.f7(4,"tour")
B.aPP=new A.bb(B.j2,"tour|l\u1eb7n|c\xe2u c\xe1|c\xe2u m\u1ef1c|ng\u1eafm san h\xf4","tour|tours|snorkel|snorkeling|snorkelling|diving|dive|fishing")
B.fu=new C.f7(2,"stay")
B.aPL=new A.bb(B.fu,"homestay|kh\xe1ch s\u1ea1n|nh\xe0 ngh\u1ec9|ph\xf2ng|ch\u1ed7 \u1edf|n\u01a1i \u1edf|ch\u1ed7 ng\u1ee7|ch\u1ed7 ngh\u1ec9|n\u01a1i ng\u1ee7|l\u01b0u tr\xfa|resort|nh\xe0 tr\u1ecd|bungalow|ng\u1ee7|ng\u1ee7 l\u1ea1i|qua \u0111\xeam|\u1edf l\u1ea1i|ngh\u1ec9 l\u1ea1i|ngh\u1ec9 \u0111\xeam|n\xean \u1edf \u0111\xe2u|\u1edf \u0111\xe2u t\u1ed1t|\u1edf khu n\xe0o|\u1edf ch\u1ed7 n\xe0o","homestay|homestays|hotel|hotels|hostel|room|rooms|accommodation|place to stay|places to stay|sleep|overnight|stay|stays|spend the night|where to stay")
B.HU=new C.f7(5,"bike")
B.aQ4=new A.bb(B.HU,"thu\xea xe|xe m\xe1y|xe \u0111i\u1ec7n|thu\xea xe m\xe1y","motorbike|motorbikes|scooter|scooters|rent a bike|electric cart|rental")
B.aw5=new C.f7(3,"eat")
B.aQh=new A.bb(B.aw5,"qu\xe1n|qu\xe1n \u0103n|nh\xe0 h\xe0ng|\u0103n g\xec|\u0103n \u1edf|\u0103n u\u1ed1ng|ch\u1ed7 \u0103n|h\u1ea3i s\u1ea3n|\u0103n s\xe1ng|\u0103n tr\u01b0a|\u0103n t\u1ed1i|qu\xe1n n\u01b0\u1edbc|c\xe0 ph\xea|cafe|\u0111\u1ed3 \u0103n|m\xf3n ngon|qu\xe1n nh\u1eadu","restaurant|restaurants|eat|food|cafe|coffee|lunch|dinner|seafood")
B.lg=new C.f7(6,"see")
B.aPz=new A.bb(B.lg,"\u0111i ch\u01a1i|ch\u01a1i g\xec|ch\u01a1i \u0111\xe2u|ch\u01a1i nh\u1eefng \u0111\xe2u|\u0111i \u0111\xe2u|\u0111i nh\u1eefng \u0111\xe2u|tham quan|\u0111i\u1ec3m \u0111\u1ebfn|c\u1ea3nh \u0111\u1eb9p|check in|c\xf3 g\xec ch\u01a1i|c\xf3 g\xec \u0111\u1eb9p|ch\u1ed7 ch\u01a1i|\u0111\u1ecba \u0111i\u1ec3m|ch\u1ed7 n\xe0o \u0111\u1eb9p|ng\u1eafm c\u1ea3nh","what to see|what to do|things to do|places to visit|places to see|sights|sightseeing|visit|what can i see|what should i see|what can i do|what should i do|what can we see|what should we see|what can we do|what should we do|should we visit|where should we go|where should i go")
B.j3=new C.f7(7,"weather")
B.aPA=new A.bb(B.j3,"th\u1eddi ti\u1ebft|m\u01b0a|n\u1eafng|s\xf3ng|gi\xf3|nhi\u1ec7t \u0111\u1ed9|bi\u1ec3n \xeam|bi\u1ec3n c\xf3 \xeam","weather|rain|waves|wind|sea calm")
B.eX=new C.f7(8,"plan")
B.aQp=new A.bb(B.eX,"l\u1ecbch tr\xecnh|l\u1eadp l\u1ecbch|x\u1ebfp l\u1ecbch|l\xean l\u1ecbch|k\u1ebf ho\u1ea1ch|l\xean k\u1ebf ho\u1ea1ch|l\u1eadp k\u1ebf ho\u1ea1ch","itinerary|plan")
B.ak_=A.a(w([B.aPP,B.aPL,B.aQ4,B.aQh,B.aPz,B.aPA,B.aQp]),A.a5("q<+(f7,h,h)>"))
B.BT=A.a(w(["\u0110i \u0111\xe2u tr\xean \u0111\u1ea3o?","L\u1ecbch t\xe0u h\xf4m nay"]),x.s)
B.fq=A.a(w(["Festivals","Ferry times today"]),x.s)
B.ak6=A.a(w(["What time is sunset?","Places to stay on \u0110\u1ea3o B\xe9"]),x.s)
B.ak9=A.a(w(["broke","broken","fractured","sprained","dislocated"]),x.s)
B.BU=A.a(w(["Ch\u1ed7 \u1edf tr\xean \u0111\u1ea3o","L\u1ecbch t\xe0u h\xf4m nay"]),x.s)
B.akc=A.a(w(["S\u1ed1 kh\u1ea9n c\u1ea5p","B\u1ec7nh vi\u1ec7n \u1edf \u0111\xe2u?"]),x.s)
B.ake=A.a(w(["Festivals","Ho\xe0ng Sa fleet"]),x.s)
B.BV=A.a(w(["Where can I rent a motorbike?","Where can I get gas?"]),x.s)
B.akl=A.a(w(["How do I get to \u0110\u1ea3o B\xe9?","Weather today"]),x.s)
B.akp=A.a(w(["Ru\u1ed9ng t\u1ecfi","Mua t\u1ecfi \u1edf \u0111\xe2u?"]),x.s)
B.akz=A.a(w(["Gi\u1ebfng X\xf3 La","B\xe3i Sau"]),x.s)
B.akC=A.a(w(["When is the garlic season?","Festivals"]),x.s)
B.akD=A.a(w(["What time is sunset?","What should I see on the island?"]),x.s)
B.akI=A.a(w(["Mua v\xe9 t\xe0u \u1edf \u0111\xe2u?","H\xe0nh l\xfd l\xean t\xe0u"]),x.s)
B.akJ=A.a(w(["th\u1eddi ti\u1ebft h\xf4m nay","th\u1eddi ti\u1ebft","tr\u1eddi h\xf4m nay","d\u1ef1 b\xe1o","d\u1ef1 b\xe1o th\u1eddi ti\u1ebft","nhi\u1ec7t \u0111\u1ed9","bao nhi\xeau \u0111\u1ed9","m\u1ea5y \u0111\u1ed9","tr\u1eddi th\u1ebf n\xe0o","tr\u1eddi sao","tr\u1eddi c\xf3 m\u01b0a","c\xf3 m\u01b0a kh\xf4ng","c\xf3 n\u1eafng kh\xf4ng","s\xf3ng cao","s\xf3ng l\u1edbn kh\xf4ng","gi\xf3 c\u1ea5p m\u1ea5y","gi\xf3 m\u1ea1nh kh\xf4ng","bi\u1ec3n \xeam kh\xf4ng","bi\u1ec3n c\xf3 \xeam","\xeam kh\xf4ng","s\xf3ng to kh\xf4ng","bi\u1ec3n h\xf4m nay","h\xf4m nay bi\u1ec3n","bi\u1ec3n th\u1ebf n\xe0o","bi\u1ec3n sao r\u1ed3i","tr\u1eddi c\xf3 l\u1ea1nh","c\xf3 l\u1ea1nh kh\xf4ng","c\xf3 n\xf3ng kh\xf4ng","n\u1eafng kh\xf4ng","tr\u1eddi th\u1ebf"]),x.s)
B.akM=A.a(w(["\u0110\u1ea3o h\xecnh th\xe0nh th\u1ebf n\xe0o?","\u0110i \u0111\xe2u tr\xean \u0111\u1ea3o?"]),x.s)
B.aRI=new A.rW(["Boat race in An H\u1ea3i and An V\u0129nh",4,"\u0111ua thuy\u1ec1n|t\u1ee9 linh|\u0111ua ghe","boat race|boat racing|dragon boat",1,7,"\u0110ua thuy\u1ec1n t\u1ee9 linh \u1edf An H\u1ea3i v\xe0 An V\u0129nh"])
B.aRJ=new A.rW(["Pomelo game in An H\u1ea3i, in the afternoon",7,"d\u1ed3i b\xf2ng","pomelo game|pomelo",1,7,"H\u1ed9i d\u1ed3i b\xf2ng \u1edf An H\u1ea3i, bu\u1ed5i chi\u1ec1u"])
B.aRF=new A.rW(["Joint boat race of the two villages",8,"\u0111ua thuy\u1ec1n|t\u1ee9 linh|\u0111ua ghe","boat race|boat racing|dragon boat",1,8,"Hai l\xe0ng \u0111ua thuy\u1ec1n chung"])
B.aRK=new A.rW(["Khao l\u1ec1 th\u1ebf l\xednh ceremony in An H\u1ea3i",19,y.v,y.R,2,20,"Khao l\u1ec1 th\u1ebf l\xednh Ho\xe0ng Sa \u1edf \u0111\xecnh An H\u1ea3i"])
B.aRG=new A.rW(["Main ceremony at L\xe2n V\u0129nh H\xf2a",25,"l\xe2n v\u0129nh h\xf2a|v\u0129nh h\xf2a","vinh hoa",2,25,"L\u1ec5 ch\xednh \u1edf L\xe2n V\u0129nh H\xf2a"])
B.aRH=new A.rW(["Khao l\u1ec1 th\u1ebf l\xednh ceremony in An V\u0129nh",15,y.v,y.R,3,16,"Khao l\u1ec1 th\u1ebf l\xednh Ho\xe0ng Sa \u1edf \u0111\xecnh An V\u0129nh"])
B.u5=A.a(w([B.aRI,B.aRJ,B.aRF,B.aRK,B.aRG,B.aRH]),x.P)
B.akQ=A.a(w(["App n\xe0y c\u1ee7a ai?","C\xe1ch d\xf9ng app"]),x.s)
B.al2=A.a(w(["m\u1ea5y ng\xe0y","\u0111i m\u1ea5y ng\xe0y","bao nhi\xeau ng\xe0y","m\u1ea5y ng\xe0y l\xe0 \u0111\u1ee7","l\u1ecbch tr\xecnh","l\u1ecbch tr\xecnh m\u1eabu","2 ng\xe0y 1 \u0111\xeam","3 ng\xe0y 2 \u0111\xeam","1 ng\xe0y","2 ng\xe0y","3 ng\xe0y"]),x.s)
B.al9=A.a(w(["Hang C\xe2u","Weather today"]),x.s)
B.ala=A.a(w(["What time is sunrise?","What should I see on the island?"]),x.s)
B.ald=A.a(w(["Hang C\xe2u","Th\u1eddi ti\u1ebft h\xf4m nay"]),x.s)
B.alg=A.a(w(["Tr\u1ea3 l\u1eddi b\u1eb1ng ti\u1ebfng Vi\u1ec7t"]),x.s)
B.aln=A.a(w(["Emergency numbers","Places to stay"]),x.s)
B.aly=A.a(w(["S\u1ed1 kh\u1ea9n c\u1ea5p","\u0110i m\u1ed9t m\xecnh \u0111\u01b0\u1ee3c kh\xf4ng?"]),x.s)
B.alz=A.a(w(["When is the garlic season?","Garlic fields"]),x.s)
B.alJ=A.a(w(["C\u1ea7n mang theo g\xec?","B\u1ec7nh vi\u1ec7n \u1edf \u0111\xe2u?"]),x.s)
B.C1=A.a(w(["First time on L\xfd S\u01a1n"]),x.s)
B.u9=A.a(w([]),x.O)
B.ok=A.a(w([]),x.a)
B.Ca=A.a(w([]),x.C)
B.a1=A.a(w([]),x.n)
B.ua=A.a(w([]),x.d)
B.amb=A.a(w(["Who made this app?","How to use the app"]),x.s)
B.Cb=A.a(w(["Where can I rent a motorbike?","What should I see on the island?"]),x.s)
B.amd=A.a(w(["\u0110i t\xe0u m\u1ea5t bao l\xe2u?","L\u1ecbch t\xe0u h\xf4m nay"]),x.s)
B.Cc=A.a(w(["L\u1ea7n \u0111\u1ea7u \u0111\u1ebfn L\xfd S\u01a1n"]),x.s)
B.a7L=A.a(w(["t\xe0u","l\u1ecbch t\xe0u","gi\u1edd t\xe0u","v\xe9 t\xe0u","gi\xe1 v\xe9 t\xe0u","c\xf3 t\xe0u kh\xf4ng","t\xe0u ch\u1ea1y","Sa K\u1ef3","c\u1ea3ng","cao t\u1ed1c","kh\u1edfi h\xe0nh","mua v\xe9","\u0111i t\xe0u","c\u1ea5m t\xe0u","bi\u1ec3n \u0111\u1ed9ng","t\u1ea1m d\u1eebng","ho\xe3n","h\u1ee7y chuy\u1ebfn","s\xf3ng"]),x.s)
B.ou=new C.no(0,"ferry")
B.anK=A.a(w(["K\u1eb9t l\u1ea1i \u0111\u1ea3o th\xec sao?","Thu\xea xe m\xe1y \u1edf \u0111\xe2u?"]),x.s)
B.aqc=A.a(w(["What if I am stuck on the island?","Where can I rent a motorbike?"]),x.s)
B.a8q=A.a(w(["ferry","ferries","boat","boats","speedboat","speedboats","ferry times","boat times","schedule","timetable","ferry ticket","ferry tickets","ferry price","sa ky","port","departure","departures","rough sea","waves","cancelled","canceled"]),x.s)
B.aPY=new A.dO("",B.aqc,B.a8q)
B.a6i=new C.dK(B.a7L,"",B.ou,null,"/booking?seg=tau",B.anK,B.aPY,D.p,D.p,"","",null,B.ax,null,null,!1)
B.ar5=A.a(w(["k\u1eb9t l\u1ea1i \u0111\u1ea3o","k\u1eb9t l\u1ea1i","k\u1eb9t \u0111\u1ea3o","b\u1ecb k\u1eb9t","m\u1eafc k\u1eb9t","k\u1eb9t tr\xean \u0111\u1ea3o","k\u1eb9t \u1edf \u0111\u1ea3o","k\u1eb9t ngo\xe0i \u0111\u1ea3o","\u0111ang k\u1eb9t"]),x.s)
B.Ct=A.a(w(["L\u1ecbch t\xe0u h\xf4m nay","S\u1ed1 kh\u1ea9n c\u1ea5p"]),x.s)
B.adE=A.a(w(["stuck","stuck on the island","stranded","cannot leave","can t leave"]),x.s)
B.aPO=new A.dO('If the ferries stop and you cannot leave yet:\n\n\u2022 Ask the place where you are staying about extra nights\n\u2022 Call the port to ask about changing or returning your ticket\n\u2022 Turn on "Tell me when ferries stop" on the Profile tab, under Ferry alerts, to get news\n\u2022 Do not hire a fishing boat or a small speedboat to cross the sea',B.BI,B.adE)
B.a6s=new C.dK(B.ar5,'N\u1ebfu t\xe0u t\u1ea1m d\u1eebng v\xe0 b\u1ea1n ch\u01b0a v\u1ec1 \u0111\u01b0\u1ee3c:\n\n\u2022 H\u1ecfi n\u01a1i \u0111ang \u1edf v\u1ec1 vi\u1ec7c \u1edf th\xeam \u0111\xeam\n\u2022 G\u1ecdi c\u1ea3ng \u0111\u1ec3 h\u1ecfi \u0111\u1ed5i ho\u1eb7c tr\u1ea3 v\xe9\n\u2022 B\u1eadt "B\xe1o khi t\xe0u ng\u1eebng ch\u1ea1y" \u1edf tab C\xe1 nh\xe2n, m\u1ee5c Th\xf4ng b\xe1o l\u1ecbch t\xe0u, \u0111\u1ec3 nh\u1eadn tin m\u1edbi\n\u2022 Kh\xf4ng thu\xea t\xe0u c\xe1 ho\u1eb7c ca n\xf4 nh\u1ecf \u0111\u1ec3 v\u01b0\u1ee3t bi\u1ec3n',null,null,"/booking?seg=tau",B.Ct,B.aPO,D.p,D.p,"","",null,B.ax,null,null,!1)
B.a9f=A.a(w(["\u0111i \u0111\xe2u","tham quan","ch\u01a1i g\xec","ch\u1ed7 ch\u01a1i","n\xean \u0111i","n\xean gh\xe9","n\xean \u0111\u1ebfn","\u0111i\u1ec3m \u0111\u1eb9p","c\u1ea3nh \u0111\u1eb9p","ch\u1ed7 \u0111\u1eb9p","check in","ch\u1ee5p \u1ea3nh","ch\u1ee5p h\xecnh","s\u1ed1ng \u1ea3o","\u0111i\u1ec3m \u0111\u1ebfn","\u0111\u1ecba \u0111i\u1ec3m","\u0111i\u1ec3m du l\u1ecbch","danh lam","th\u1eafng c\u1ea3nh"]),x.s)
B.aqp=A.a(w(["Ch\xf9a Hang","\u0110\u1ec9nh Th\u1edbi L\u1edbi","H\xf2n M\xf9 Cu","Tour \u0110\u1ea3o B\xe9"]),x.s)
B.acT=A.a(w(["Ch\xf9a Hang","Th\u1edbi L\u1edbi Peak","H\xf2n M\xf9 Cu","\u0110\u1ea3o B\xe9 tour"]),x.s)
B.afY=A.a(w(["where to go","what to do","what to see","should i see","things to do","sightseeing","sights","sight","places to see","places to visit","visit","attractions","photo spots","beach","beaches"]),x.s)
B.aPw=new A.dO("The main sights on L\xfd S\u01a1n:\n\n\u2022 \u0110\u1ea3o B\xe9: clear sea, small sandy beaches between the rocks\n\u2022 T\xf2 V\xf2 Gate: a volcanic rock arch by the sea, good for sunset\n\u2022 Ch\xf9a Hang: a pagoda inside a cave\n\u2022 Th\u1edbi L\u1edbi Peak: the crater of the highest volcano on the island\n\u2022 Hang C\xe2u: a seaside cave\n\u2022 H\xf2n M\xf9 Cu: watch the sunrise\n\u2022 \xc2m Linh T\u1ef1, An V\u0129nh Communal House and the Ho\xe0ng Sa Fleet Museum: the story of the Ho\xe0ng Sa sailors\n\u2022 Garlic fields: a familiar sight on the island\n\nThe page Places to see lists every place by group.",B.acT,B.afY)
B.a6A=new C.dK(B.a9f,"C\xe1c \u0111i\u1ec3m \u0111\u1ebfn n\u1ed5i b\u1eadt \u1edf L\xfd S\u01a1n:\n\n\u2022 \u0110\u1ea3o B\xe9: bi\u1ec3n trong, b\xe3i c\xe1t nh\u1ecf gi\u1eefa gh\u1ec1nh \u0111\xe1\n\u2022 C\u1ed5ng T\xf2 V\xf2: v\xf2m \u0111\xe1 n\xfai l\u1eeda s\xe1t bi\u1ec3n, ng\u1eafm ho\xe0ng h\xf4n\n\u2022 Ch\xf9a Hang: ch\xf9a n\u1eb1m trong hang \u0111\xe1\n\u2022 \u0110\u1ec9nh Th\u1edbi L\u1edbi: mi\u1ec7ng n\xfai l\u1eeda cao nh\u1ea5t \u0111\u1ea3o\n\u2022 Hang C\xe2u: hang \u0111\xe1 ven bi\u1ec3n\n\u2022 H\xf2n M\xf9 Cu: \u0111\xf3n b\xecnh minh\n\u2022 \xc2m Linh T\u1ef1, \u0111\xecnh An V\u0129nh, Nh\xe0 tr\u01b0ng b\xe0y H\u1ea3i \u0111\u1ed9i Ho\xe0ng Sa: d\u1ea5u t\xedch l\xednh Ho\xe0ng Sa\n\u2022 Ru\u1ed9ng t\u1ecfi: h\xecnh \u1ea3nh quen thu\u1ed9c c\u1ee7a \u0111\u1ea3o\n\nTrang \u0110i\u1ec3m \u0111\u1ebfn n\u1ed5i b\u1eadt c\xf3 \u0111\u1ee7 m\u1ecdi n\u01a1i, chia theo nh\xf3m.",null,null,"/sights",B.aqp,B.aPw,D.p,D.p,"","",null,B.ax,null,null,!1)
B.u_=A.a(w(["Ch\xf9a Hang"]),x.s)
B.er=new C.no(6,"sight")
B.aka=A.a(w(["Hang C\xe2u","Thu\xea xe m\xe1y \u1edf \u0111\xe2u?"]),x.s)
B.aml=A.a(w(["Hang C\xe2u","Where can I rent a motorbike?"]),x.s)
B.ara=A.a(w(["chua hang","cave pagoda"]),x.s)
B.aPX=new A.dO("",B.aml,B.ara)
B.a6C=new C.dK(B.u_,"",B.er,"sight_chuahang","/sight/sight_chuahang",B.aka,B.aPX,D.p,D.p,"","",null,B.ax,null,null,!1)
B.aoi=A.a(w(["Th\u1edbi L\u1edbi","\u0111\u1ec9nh Th\u1edbi L\u1edbi","n\xfai l\u1eeda"]),x.s)
B.aed=A.a(w(["C\u1ed5ng T\xf2 V\xf2","Thu\xea xe m\xe1y \u1edf \u0111\xe2u?"]),x.s)
B.amG=A.a(w(["T\xf2 V\xf2 Gate","Where can I rent a motorbike?"]),x.s)
B.apa=A.a(w(["thoi loi","thoi loi peak","volcano","volcanoes","crater"]),x.s)
B.aQr=new A.dO("",B.amG,B.apa)
B.a6o=new C.dK(B.aoi,"",B.er,"sight_thoiloi","/sight/sight_thoiloi",B.aed,B.aQr,D.p,D.p,"","",null,B.ax,null,null,!1)
B.apj=A.a(w(["Ho\xe0ng Sa","h\u1ea3i \u0111\u1ed9i Ho\xe0ng Sa","\u0111\u1ed9i Ho\xe0ng Sa","l\xednh Ho\xe0ng Sa","khao l\u1ec1","khao l\u1ec1 th\u1ebf l\xednh","m\u1ed9 gi\xf3"]),x.s)
B.aqe=A.a(w(["C\xe2u chuy\u1ec7n c\u1ee7a \u0111\u1ea3o","\u0110i \u0111\xe2u tr\xean \u0111\u1ea3o?"]),x.s)
B.ajB=A.a(w(["Island stories","What should I see on the island?"]),x.s)
B.aaV=A.a(w(["hoang sa","hoang sa fleet","hoang sa sailors","paracel","paracels","khao le","wind tomb","wind tombs"]),x.s)
B.aQb=new A.dO("In the early 17th century the Nguy\u1ec5n lords set up the Ho\xe0ng Sa fleet, with 70 men from An V\u0129nh. The Khao l\u1ec1 th\u1ebf l\xednh ceremony is held in their memory: on the 19th and 20th of the 2nd lunar month in An H\u1ea3i, and on the 15th and 16th of the 3rd in An V\u0129nh. Some years the dates move by a few days, so ask first.\n\nYou can hear the whole story in the app.",B.ajB,B.aaV)
B.a6e=new C.dK(B.apj,"\u0110\u1ea7u th\u1ebf k\u1ef7 17, ch\xfaa Nguy\u1ec5n Ph\xfac Nguy\xean l\u1eadp \u0111\u1ed9i Ho\xe0ng Sa. \u0110\u1ed9i c\xf3 70 ng\u01b0\u1eddi, l\u1ea5y t\u1eeb x\xe3 An V\u0129nh. Ng\u01b0\u1eddi d\xe2n l\xe0m l\u1ec5 khao l\u1ec1 th\u1ebf l\xednh \u0111\u1ec3 t\u01b0\u1edfng nh\u1edb h\u1ecd: ng\xe0y 19 v\xe0 20 th\xe1ng 2 \xe2m l\u1ecbch \u1edf \u0111\xecnh An H\u1ea3i, ng\xe0y 15 v\xe0 16 th\xe1ng 3 \u1edf \u0111\xecnh An V\u0129nh. C\xf3 n\u0103m l\u1ec5 d\u1eddi m\u1ed9t v\xe0i ng\xe0y, n\xean h\u1ecfi tr\u01b0\u1edbc.\n\nB\u1ea1n nghe tr\u1ecdn c\xe2u chuy\u1ec7n trong app.",null,null,"/listen/story_hoangsa",B.aqe,B.aQb,D.p,D.p,"","",null,B.ax,null,null,!1)
B.aaf=A.a(w(["l\u1ec5 h\u1ed9i","l\u1ec5 g\xec","l\u1ec5 n\xe0o","ng\xe0y l\u1ec5","c\xf3 l\u1ec5","c\xfang","h\u1ed9i","\u0111ua thuy\u1ec1n","t\u1ee9 linh","d\u1ed3i b\xf2ng","l\u1ec5 h\u1ed9i L\xfd S\u01a1n","l\u1ec5 h\u1ed9i \u0111\u1ea7u n\u0103m"]),x.s)
B.a7z=A.a(w(["H\u1ea3i \u0111\u1ed9i Ho\xe0ng Sa","L\u1ecbch t\xe0u h\xf4m nay"]),x.s)
B.aq6=A.a(w(["Ho\xe0ng Sa fleet","Ferry times today"]),x.s)
B.adw=A.a(w(["festival","festivals","boat race","pomelo game","events"]),x.s)
B.aQ8=new A.dO("The main festivals, by the lunar calendar:\n\n\u2022 Days 4 to 7 of T\u1ebft: the boat race in An H\u1ea3i and An V\u0129nh. On day 8 the two villages race together\n\u2022 Afternoon of day 7 of T\u1ebft: the pomelo game in An H\u1ea3i\n\u2022 19th and 20th of month 2: the Khao l\u1ec1 th\u1ebf l\xednh ceremony in An H\u1ea3i\n\u2022 15th and 16th of month 3: the Khao l\u1ec1 th\u1ebf l\xednh ceremony in An V\u0129nh\n\nSome years the dates change, so ask before you buy tickets.",B.aq6,B.adw)
B.a6j=new C.dK(B.aaf,"C\xe1c l\u1ec5 h\u1ed9i ch\xednh tr\xean \u0111\u1ea3o, t\xednh theo \xe2m l\u1ecbch:\n\n\u2022 M\xf9ng 4 \u0111\u1ebfn m\xf9ng 7 T\u1ebft: \u0111ua thuy\u1ec1n t\u1ee9 linh \u1edf hai l\xe0ng An H\u1ea3i v\xe0 An V\u0129nh. M\xf9ng 8 hai l\xe0ng \u0111ua chung\n\u2022 Chi\u1ec1u m\xf9ng 7 T\u1ebft: h\u1ed9i d\u1ed3i b\xf2ng \u1edf An H\u1ea3i\n\u2022 19 v\xe0 20 th\xe1ng 2: l\u1ec5 khao l\u1ec1 th\u1ebf l\xednh Ho\xe0ng Sa \u1edf \u0111\xecnh An H\u1ea3i\n\u2022 15 v\xe0 16 th\xe1ng 3: l\u1ec5 khao l\u1ec1 th\u1ebf l\xednh Ho\xe0ng Sa \u1edf \u0111\xecnh An V\u0129nh\n\nC\xf3 n\u0103m ng\xe0y l\u1ec5 thay \u0111\u1ed5i, n\xean h\u1ecfi tr\u01b0\u1edbc khi \u0111\u1eb7t v\xe9.",null,null,"/handbook",B.a7z,B.aQ8,D.p,D.p,"","",null,B.ax,null,null,!1)
B.a9s=A.a(w(["c\xe2u chuy\u1ec7n","c\xe2u chuy\u1ec7n c\u1ee7a \u0111\u1ea3o","k\u1ec3 chuy\u1ec7n","l\u1ecbch s\u1eed \u0111\u1ea3o"]),x.s)
B.arp=A.a(w(["H\u1ea3i \u0111\u1ed9i Ho\xe0ng Sa","\u0110\u1ec9nh Th\u1edbi L\u1edbi"]),x.s)
B.a9t=A.a(w(["Ho\xe0ng Sa fleet","Th\u1edbi L\u1edbi Peak"]),x.s)
B.acb=A.a(w(["story","stories","island stories","history","history of the island"]),x.s)
B.aPx=new A.dO("The app has three stories to hear or read: the volcanoes of L\xfd S\u01a1n, growing shallots and garlic, and the sailors of Ho\xe0ng Sa.",B.a9t,B.acb)
B.a6n=new C.dK(B.a9s,"App c\xf3 ba c\xe2u chuy\u1ec7n \u0111\u1ec3 nghe ho\u1eb7c \u0111\u1ecdc: n\xfai l\u1eeda L\xfd S\u01a1n, ngh\u1ec1 tr\u1ed3ng h\xe0nh t\u1ecfi v\xe0 nh\u1eefng ng\u01b0\u1eddi l\xednh Ho\xe0ng Sa.",null,null,"/listen",B.arp,B.aPx,D.p,D.p,"","",null,B.ax,null,null,!1)
B.aag=A.a(w(["T\xf2 V\xf2","c\u1ed5ng T\xf2 V\xf2","ho\xe0ng h\xf4n"]),x.s)
B.aj4=A.a(w(["\u0110i \u0111\xe2u tr\xean \u0111\u1ea3o?"]),x.s)
B.apo=A.a(w(["What should I see on the island?"]),x.s)
B.aqS=A.a(w(["to vo","to vo gate","rock arch","sunset"]),x.s)
B.aQj=new A.dO("",B.apo,B.aqS)
B.a6c=new C.dK(B.aag,"",B.er,"sight_tovo","/sight/sight_tovo",B.aj4,B.aQj,D.p,D.p,"","",null,B.ax,null,null,!1)
B.app=A.a(w(["Hang C\xe2u"]),x.s)
B.aaa=A.a(w(["hang cau","hang cau cave"]),x.s)
B.aPR=new A.dO("",B.u_,B.aaa)
B.a6m=new C.dK(B.app,"",B.er,"sight_hangcau","/sight/sight_hangcau",B.u_,B.aPR,D.p,D.p,"","",null,B.ax,null,null,!1)
B.aeg=A.a(w(["\u0110\u1ea3o B\xe9","An B\xecnh"]),x.s)
B.aqZ=A.a(w(["Tour \u0110\u1ea3o B\xe9","L\u1ecbch t\xe0u h\xf4m nay"]),x.s)
B.a8j=A.a(w(["\u0110\u1ea3o B\xe9 tour","Ferry times today"]),x.s)
B.acY=A.a(w(["dao be","small island","an binh"]),x.s)
B.aQ6=new A.dO("",B.a8j,B.acY)
B.a6w=new C.dK(B.aeg,"",B.er,"sight_daobe","/sight/sight_daobe",B.aqZ,B.aQ6,D.p,D.p,"","",null,B.ax,null,null,!1)
B.aqL=A.a(w(["tour","tour \u0110\u1ea3o B\xe9","\u0111\u1eb7t tour","l\u1eb7n","san h\xf4","cano","ca n\xf4","thuy\u1ec1n th\xfang","c\xe2u c\xe1"]),x.s)
B.ov=new C.no(3,"tour")
B.agj=A.a(w(["\u0110\u1ea3o B\xe9","M\xf9a n\xe0o \u0111\u1eb9p nh\u1ea5t?"]),x.s)
B.aoN=A.a(w(["\u0110\u1ea3o B\xe9","When is the best season?"]),x.s)
B.akF=A.a(w(["tour","tours","dao be tour","book a tour","snorkel","snorkeling","snorkelling","diving","dive","scuba","coral","basket boat","fishing"]),x.s)
B.aQa=new A.dO("",B.aoN,B.akF)
B.a6l=new C.dK(B.aqL,"",B.ov,null,"/booking?seg=tour",B.agj,B.aQa,D.p,D.p,"","",null,B.ax,null,null,!1)
B.akm=A.a(w(["\u0103n","\u0103n g\xec","\u0111\xf3i","\u0111\xf3i b\u1ee5ng","th\xe8m","kh\xe1t","kh\xe1t n\u01b0\u1edbc","tr\xe0 s\u1eefa","u\u1ed1ng n\u01b0\u1edbc","gi\u1ea3i kh\xe1t","\u0103n \u1edf","\u0103n s\xe1ng","\u0103n tr\u01b0a","\u0103n t\u1ed1i","\u0103n u\u1ed1ng","qu\xe1n nh\u1eadu","c\xe0 ph\xea","b\xfan","ph\u1edf","ch\xe1o","l\u1ea9u","b\xe1nh x\xe8o","cua hu\u1ef3nh \u0111\u1ebf","qu\xe1n","qu\xe1n \u0103n","qu\xe1n n\xe0o","h\u1ea3i s\u1ea3n","nh\xe0 h\xe0ng","g\u1ecfi t\u1ecfi","m\xf3n ngon"]),x.s)
B.kV=new C.no(2,"eat")
B.aqD=A.a(w(["\u0110\u1eb7c s\u1ea3n n\xe0o n\xean mua?","Thu\xea xe m\xe1y \u1edf \u0111\xe2u?"]),x.s)
B.anw=A.a(w(["What should I buy to take home?","Where can I rent a motorbike?"]),x.s)
B.aoF=A.a(w(["eat","food","eating","restaurant","restaurants","places to eat","seafood","garlic salad","lunch","dinner","breakfast","hungry","thirsty","cafe","coffee","bubble tea","milk tea","smoothie","drinks","juice"]),x.s)
B.aPy=new A.dO("",B.anw,B.aoF)
B.a6r=new C.dK(B.akm,"",B.kV,null,"/booking?seg=eat",B.aqD,B.aPy,D.p,D.p,"","",null,B.ax,null,null,!1)
B.aqG=A.a(w(["homestay","ph\xf2ng","\u0111\u1eb7t ph\xf2ng","gi\xe1 ph\xf2ng","ngh\u1ec9","kh\xe1ch s\u1ea1n","l\u01b0u tr\xfa","ch\u1ed7 \u1edf","n\u01a1i \u1edf","ch\u1ed7 n\xe0o \u1edf","nh\xe0 ngh\u1ec9","nh\xe0 tr\u1ecd","n\u1ea5u \u0103n","t\u1ef1 n\u1ea5u","gi\u1eb7t \u0111\u1ed3","ng\u1ee7","\u1edf l\u1ea1i"]),x.s)
B.kU=new C.no(1,"stay")
B.adq=A.a(w(["Thu\xea xe m\xe1y \u1edf \u0111\xe2u?","L\u1ea7n \u0111\u1ea7u \u0111\u1ebfn L\xfd S\u01a1n"]),x.s)
B.anp=A.a(w(["Where can I rent a motorbike?","First time on L\xfd S\u01a1n"]),x.s)
B.abl=A.a(w(["homestay","homestays","hotel","hotels","room","rooms","place to stay","places to stay","where to stay","stays","accommodation","sleep","book a room","stay overnight"]),x.s)
B.aPN=new A.dO("",B.anp,B.abl)
B.a6p=new C.dK(B.aqG,"",B.kU,null,"/booking?seg=stay",B.adq,B.aPN,D.p,D.p,"","",null,B.ax,null,null,!1)
B.afM=A.a(w(["xe m\xe1y","thu\xea xe","thu\xea xe m\xe1y","xe \u0111i\u1ec7n","di chuy\u1ec3n","\u0111i l\u1ea1i"]),x.s)
B.ow=new C.no(4,"bike")
B.abq=A.a(w(["\u0110\u1ec9nh Th\u1edbi L\u1edbi","\u0110\u1ed5 x\u0103ng \u1edf \u0111\xe2u?"]),x.s)
B.arq=A.a(w(["Th\u1edbi L\u1edbi Peak","Where can I get gas?"]),x.s)
B.act=A.a(w(["motorbike","motorbikes","scooter","scooters","bike","bikes","rent a motorbike","rent a bike","rental","electric cart","electric carts","electric car","getting around","get around","transport"]),x.s)
B.aQi=new A.dO("",B.arq,B.act)
B.a6g=new C.dK(B.afM,"",B.ow,null,"/booking?seg=bike",B.abq,B.aQi,D.p,D.p,"","",null,B.ax,null,null,!1)
B.ac5=A.a(w(["t\u1ecfi","\u0111\u1eb7c s\u1ea3n","qu\xe0","mua qu\xe0","h\xe0nh t\xedm","mang v\u1ec1"]),x.s)
B.a7E=A.a(w(["Qu\xe1n \u0103n tr\xean \u0111\u1ea3o","\u0110i \u0111\xe2u tr\xean \u0111\u1ea3o?"]),x.s)
B.apb=A.a(w(["Places to eat","What should I see on the island?"]),x.s)
B.adF=A.a(w(["garlic","specialty","specialties","souvenir","souvenirs","gift","gifts","what to buy","should i buy","shallot","shallots","take home","seaweed"]),x.s)
B.aPG=new A.dO("Garlic is the best-known product of the island. Lonely garlic is a bulb with only one clove.\n\nThere are also shallots, ramie leaf cakes, seaweed, dried seafood and fish sauce.\n\nWhen you buy:\n\u2022 Ask for the price per kilo first\n\u2022 Ask where it was grown, because L\xfd S\u01a1n garlic has a protected geographical indication",B.apb,B.adF)
B.a6z=new C.dK(B.ac5,"T\u1ecfi l\xe0 \u0111\u1eb7c s\u1ea3n n\u1ed5i ti\u1ebfng nh\u1ea5t c\u1ee7a \u0111\u1ea3o. T\u1ecfi c\xf4 \u0111\u01a1n l\xe0 lo\u1ea1i c\u1ee7 ch\u1ec9 c\xf3 m\u1ed9t t\xe9p.\n\nNgo\xe0i ra c\xf3 h\xe0nh t\xedm, b\xe1nh \xedt l\xe1 gai, rong bi\u1ec3n, h\u1ea3i s\u1ea3n kh\xf4 v\xe0 n\u01b0\u1edbc m\u1eafm.\n\nKhi mua:\n\u2022 H\u1ecfi r\xf5 gi\xe1 theo kg tr\u01b0\u1edbc\n\u2022 H\u1ecfi ngu\u1ed3n g\u1ed1c, v\xec t\u1ecfi L\xfd S\u01a1n \u0111\xe3 \u0111\u01b0\u1ee3c b\u1ea3o h\u1ed9 ch\u1ec9 d\u1eabn \u0111\u1ecba l\xfd",null,null,"/specialties",B.a7E,B.aPG,D.p,D.p,"","",null,B.ax,null,null,!1)
B.akt=A.a(w(["chia ti\u1ec1n","t\xednh ti\u1ec1n nh\xf3m","chi ti\xeau nh\xf3m","ai tr\u1ea3 ti\u1ec1n"]),x.s)
B.arL=A.a(w(["L\u1eadp l\u1ecbch tr\xecnh 2 ng\xe0y","Mua \u0111\u1eb7c s\u1ea3n g\xec?"]),x.s)
B.acd=A.a(w(["Plan 2 days","What should I buy to take home?"]),x.s)
B.arJ=A.a(w(["split","split the bill","split money","split costs","shared expenses","group expenses","who pays"]),x.s)
B.aQf=new A.dO("The app has a page for shared expenses. Write down who paid for what, and the app works out who pays whom.",B.acd,B.arJ)
B.a6t=new C.dK(B.akt,"App c\xf3 s\u1ed5 chia ti\u1ec1n. B\u1ea1n ghi ai tr\u1ea3 kho\u1ea3n n\xe0o, app t\xednh ai chuy\u1ec3n cho ai.",null,null,"/trip/money",B.arL,B.aQf,D.p,D.p,"","",null,B.ax,null,null,!1)
B.abP=A.a(w(["m\u01b0a","th\u1eddi ti\u1ebft","n\u1eafng","gi\xf3","m\xf9a n\xe0o","m\xf9a \u0111\u1eb9p","th\xe1ng m\u1ea5y","khi n\xe0o \u0111i"]),x.s)
B.aqh=A.a(w(["L\u1ecbch t\xe0u h\xf4m nay","Tr\u1eddi m\u01b0a \u0111i \u0111\xe2u?"]),x.s)
B.ae3=A.a(w(["Ferry times today","What to do when it rains?"]),x.s)
B.abz=A.a(w(["weather","rain","raining","sunny","wind","windy","season","best season","best time","best month","which month","when to go"]),x.s)
B.aPV=new A.dO("The dry season is from March to August, and the sea is usually calmer then. At the end and the start of the year it is often rough, and ferries may stop for many days.\n\nThe current weather (temperature, wind, waves) is at the top of Home.",B.ae3,B.abz)
B.a6d=new C.dK(B.abP,"M\xf9a kh\xf4 t\u1eeb th\xe1ng 3 \u0111\u1ebfn th\xe1ng 8, bi\u1ec3n th\u01b0\u1eddng \xeam h\u01a1n. Cu\u1ed1i n\u0103m v\xe0 \u0111\u1ea7u n\u0103m hay c\xf3 bi\u1ec3n \u0111\u1ed9ng, t\xe0u c\xf3 th\u1ec3 d\u1eebng nhi\u1ec1u ng\xe0y.\n\nTh\u1eddi ti\u1ebft hi\u1ec7n t\u1ea1i (nhi\u1ec7t \u0111\u1ed9, gi\xf3, s\xf3ng) c\xf3 \u1edf \u0111\u1ea7u Trang ch\u1ee7.",null,null,"/home",B.aqh,B.aPV,D.p,D.p,"","",null,B.ax,null,null,!1)
B.ako=A.a(w(["tr\u1eddi m\u01b0a","ng\xe0y m\u01b0a ch\u01a1i g\xec","m\u01b0a ch\u01a1i g\xec","m\u01b0a l\xe0m g\xec","m\u01b0a th\xec l\xe0m g\xec","m\u01b0a th\xec \u0111i \u0111\xe2u","g\u1eb7p m\u01b0a","ng\xe0y m\u01b0a","chi\u1ec1u m\u01b0a","m\u01b0a \u0111i \u0111\xe2u","tr\u1eddi m\u01b0a \u0111i \u0111\xe2u","chi\u1ec1u m\u01b0a \u0111i \u0111\xe2u"]),x.s)
B.alf=A.a(w(["Ch\xf9a Hang","Qu\xe1n \u0103n tr\xean \u0111\u1ea3o"]),x.s)
B.ad8=A.a(w(["Ch\xf9a Hang","Places to eat"]),x.s)
B.anU=A.a(w(["when it rains","rainy day","rainy","if it rains","in the rain"]),x.s)
B.aQ_=new A.dO("When it rains, you can:\n\n\u2022 Visit Ch\xf9a Hang, where the shrine is inside a cave\n\u2022 Sit in a restaurant or a drinks shop\n\nWet roads and rocks are very slippery: ride slowly and keep away from the rocks by the sea.",B.ad8,B.anU)
B.a6u=new C.dK(B.ako,"Khi tr\u1eddi m\u01b0a, b\u1ea1n c\xf3 th\u1ec3:\n\n\u2022 Gh\xe9 Ch\xf9a Hang, ph\u1ea7n th\u1edd n\u1eb1m trong hang \u0111\xe1\n\u2022 Ng\u1ed3i qu\xe1n \u0103n ho\u1eb7c qu\xe1n n\u01b0\u1edbc\n\n\u0110\u01b0\u1eddng v\xe0 \u0111\xe1 \u01b0\u1edbt r\u1ea5t tr\u01a1n: \u0111i xe ch\u1eadm, tr\xe1nh gh\u1ec1nh \u0111\xe1 s\xe1t bi\u1ec3n.",null,null,null,B.alf,B.aQ_,D.p,D.p,"","",null,B.ax,null,null,!1)
B.aob=A.a(w(["m\u1eb9o","mu\u1ed1n \u0111i l\xfd s\u01a1n","\u0111\u1ecbnh \u0111i l\xfd s\u01a1n","s\u1eafp \u0111i l\xfd s\u01a1n","t\u01b0 v\u1ea5n","gi\xfap t\xf4i v\u1edbi","gi\xfap m\xecnh v\u1edbi","b\u1eaft \u0111\u1ea7u t\u1eeb \u0111\xe2u","c\u1ea7n bi\u1ebft g\xec","l\u1ea7n \u0111\u1ea7u","l\u1ea7n \u0111\u1ea7u \u0111\u1ebfn L\xfd S\u01a1n","chu\u1ea9n b\u1ecb","mang g\xec","mang theo","mang theo g\xec","\u0111em g\xec","\u0111em theo","\u0111\u1ed3 d\xf9ng","l\u01b0u \xfd","kinh nghi\u1ec7m","c\u1ea9m nang"]),x.s)
B.a8g=A.a(w(["L\u1ecbch t\xe0u h\xf4m nay","\u0110i m\u1ea5y ng\xe0y l\xe0 \u0111\u1ee7?"]),x.s)
B.acv=A.a(w(["Ferry times today","How many days do I need?"]),x.s)
B.aju=A.a(w(["tips","tip","first time","first time on ly son","prepare","pack","packing","what to bring","bring","advice","handbook","id card"]),x.s)
B.aQx=new A.dO("For your first time on L\xfd S\u01a1n:\n\n\u2022 Check the ferry times right before you go, ferries stop in rough sea\n\u2022 Bring your passport or ID card to buy ferry tickets\n\u2022 Bring enough cash\n\u2022 Bring sunscreen, a hat and shoes with a good grip\n\u2022 If you get seasick, bring medicine\n\nThe handbook in the app has more details.",B.acv,B.aju)
B.a6v=new C.dK(B.aob,"Cho ng\u01b0\u1eddi l\u1ea7n \u0111\u1ea7u \u0111\u1ebfn L\xfd S\u01a1n:\n\n\u2022 Ki\u1ec3m tra l\u1ecbch t\xe0u ngay tr\u01b0\u1edbc ng\xe0y \u0111i, bi\u1ec3n \u0111\u1ed9ng l\xe0 t\xe0u d\u1eebng\n\u2022 Mang gi\u1ea5y t\u1edd t\xf9y th\xe2n \u0111\u1ec3 mua v\xe9 t\xe0u\n\u2022 Mang \u0111\u1ee7 ti\u1ec1n m\u1eb7t\n\u2022 Mang kem ch\u1ed1ng n\u1eafng, m\u0169, gi\xe0y b\xe1m t\u1ed1t\n\u2022 Ng\u01b0\u1eddi d\u1ec5 say s\xf3ng n\xean chu\u1ea9n b\u1ecb thu\u1ed1c\n\nC\u1ea9m nang trong app c\xf3 h\u01b0\u1edbng d\u1eabn chi ti\u1ebft h\u01a1n.",null,null,"/handbook",B.a8g,B.aQx,D.p,D.p,"","",null,B.ax,null,null,!1)
B.aa7=A.a(w(["bao l\xe2u","m\u1ea5y ng\xe0y","\u0111i m\u1ea5y ng\xe0y","l\u1ecbch tr\xecnh","k\u1ebf ho\u1ea1ch","2 ng\xe0y 1 \u0111\xeam","3 ng\xe0y"]),x.s)
B.aU=A.a(w(["L\u1ecbch t\xe0u h\xf4m nay","\u0110i \u0111\xe2u tr\xean \u0111\u1ea3o?"]),x.s)
B.aO=A.a(w(["Ferry times today","What should I see on the island?"]),x.s)
B.ajU=A.a(w(["how long","how many days","itinerary","itineraries","2 days 1 night","1 day","2 days","plan","3 days","sample plan"]),x.s)
B.aQ9=new A.dO("The app has sample itineraries for 1 day, 2 days and 3 days. You can also plan your own trip by date, number of people and interests.\n\nTimes in the itineraries are only a guide. For the real ferry times, see Ferries.",B.aO,B.ajU)
B.a6y=new C.dK(B.aa7,"App c\xf3 l\u1ecbch tr\xecnh m\u1eabu 1 ng\xe0y, 2 ng\xe0y 1 \u0111\xeam v\xe0 3 ng\xe0y 2 \u0111\xeam. B\u1ea1n c\u0169ng c\xf3 th\u1ec3 l\u1eadp chuy\u1ebfn \u0111i ri\xeang theo ng\xe0y \u0111i, s\u1ed1 ng\u01b0\u1eddi v\xe0 s\u1edf th\xedch.\n\nGi\u1edd trong l\u1ecbch tr\xecnh ch\u1ec9 \u0111\u1ec3 tham kh\u1ea3o. Gi\u1edd t\xe0u th\u1eadt xem \u1edf m\u1ee5c L\u1ecbch t\xe0u.",null,null,"/itinerary",B.aU,B.aQ9,D.p,D.p,"","",null,B.ax,null,null,!0)
B.apF=A.a(w(["gi\xe1","bao nhi\xeau ti\u1ec1n","chi ph\xed","ng\xe2n s\xe1ch","t\u1ed1n bao nhi\xeau"]),x.s)
B.ajj=A.a(w(["Gi\xe1 ph\xf2ng","Thu\xea xe m\xe1y","Tour \u0110\u1ea3o B\xe9","Gi\xe1 v\xe9 t\xe0u"]),x.s)
B.afE=A.a(w(["Room prices","Motorbike rental","\u0110\u1ea3o B\xe9 tour","Ferry price"]),x.s)
B.alq=A.a(w(["price","prices","how much","cost","costs","budget","expensive","cheap"]),x.s)
B.aQ5=new A.dO("Which prices would you like to know? I have guide prices for some stays, places to eat, tours and rentals. Prices can change, so please ask again before you book.",B.afE,B.alq)
B.a6h=new C.dK(B.apF,"B\u1ea1n mu\u1ed1n h\u1ecfi gi\xe1 m\u1ee5c n\xe0o? M\xecnh c\xf3 gi\xe1 tham kh\u1ea3o c\u1ee7a m\u1ed9t s\u1ed1 n\u01a1i \u1edf, qu\xe1n \u0103n, tour v\xe0 xe. Gi\xe1 c\xf3 th\u1ec3 thay \u0111\u1ed5i, n\xean h\u1ecfi l\u1ea1i tr\u01b0\u1edbc khi \u0111\u1eb7t.",null,null,null,B.ajj,B.aQ5,D.p,D.p,"","",null,B.ax,null,null,!0)
B.al4=A.a(w(["L\xfd S\u01a1n \u1edf \u0111\xe2u","gi\u1edbi thi\u1ec7u","m\u1ea5y h\xf2n","m\u1ea5y \u0111\u1ea3o","m\u1ea5y h\xf2n \u0111\u1ea3o","bao nhi\xeau \u0111\u1ea3o","g\u1ed3m nh\u1eefng \u0111\u1ea3o n\xe0o","bao xa","d\xe2n s\u1ed1","thu\u1ed9c t\u1ec9nh n\xe0o"]),x.s)
B.ajH=A.a(w(["L\u1ecbch t\xe0u h\xf4m nay","L\u1ea7n \u0111\u1ea7u \u0111\u1ebfn L\xfd S\u01a1n"]),x.s)
B.a7W=A.a(w(["Ferry times today","First time on L\xfd S\u01a1n"]),x.s)
B.afl=A.a(w(["where is ly son","about ly son","how far","population","which province","quang ngai"]),x.s)
B.aPv=new A.dO("L\xfd S\u01a1n is a special zone of Qu\u1ea3ng Ng\xe3i province, made up of the main island and \u0110\u1ea3o B\xe9, about 10.4 km\xb2 in all. Volcanoes built it about 1 million years ago, and it is known for its shallots and garlic. Its old name is C\xf9 Lao R\xe9.\n\nIt is about 15 nautical miles, almost 28 km, from Sa K\u1ef3 port, where the speedboats leave.",B.a7W,B.afl)
B.a6B=new C.dK(B.al4,"L\xfd S\u01a1n l\xe0 \u0111\u1eb7c khu thu\u1ed9c t\u1ec9nh Qu\u1ea3ng Ng\xe3i, g\u1ed3m \u0110\u1ea3o L\u1edbn v\xe0 \u0110\u1ea3o B\xe9, r\u1ed9ng kho\u1ea3ng 10,4 km\xb2. \u0110\u1ea3o do n\xfai l\u1eeda t\u1ea1o n\xean kho\u1ea3ng 1 tri\u1ec7u n\u0103m tr\u01b0\u1edbc, n\u1ed5i ti\u1ebfng v\u1edbi c\xe2y h\xe0nh, c\xe2y t\u1ecfi. T\xean c\u0169 c\u1ee7a \u0111\u1ea3o l\xe0 C\xf9 Lao R\xe9.\n\n\u0110\u1ea3o c\xe1ch c\u1ea3ng Sa K\u1ef3 kho\u1ea3ng 15 h\u1ea3i l\xfd, g\u1ea7n 28 km. T\u1eeb \u0111\u1ea5t li\u1ec1n, kh\xe1ch \u0111i t\xe0u cao t\u1ed1c t\u1ea1i c\u1ea3ng n\xe0y.",null,null,"/home",B.ajH,B.aPv,D.p,D.p,"","",null,B.ax,null,null,!1)
B.a8P=A.a(w(["SOS","c\u1ea5p c\u1ee9u","b\u1ec7nh vi\u1ec7n","tr\u1ea1m y t\u1ebf","c\xf4ng an","kh\u1ea9n c\u1ea5p","s\u1ed1 kh\u1ea9n c\u1ea5p","c\u1ee9u","tai n\u1ea1n","\u0111u\u1ed1i n\u01b0\u1edbc","ch\u1ebft \u0111u\u1ed1i","h\u1ecfa ho\u1ea1n","b\u1ecb ch\xe1y","ch\xe1y nh\xe0","ch\xe1y r\u1eebng","m\u1ea5t t\xedch","c\u1ee9u n\u1ea1n","c\u1ee9u h\u1ed9","ng\u1ea5t","b\u1ea5t t\u1ec9nh","x\u1ec9u","kh\xf3 th\u1edf","ch\u1ea3y m\xe1u","co gi\u1eadt","ng\u1ed9 \u0111\u1ed9c","\u0111\u1ed9t qu\u1ef5","g\xe3y tay","g\xe3y ch\xe2n","g\xe3y x\u01b0\u01a1ng","\u0111au tim","\u0111au d\u1eef d\u1ed9i","\u0111au b\u1ee5ng d\u1eef d\u1ed9i","\u0111au qu\xe1","s\u1ed1t cao","r\u1eafn c\u1eafn","s\u1ee9a c\u1eafn","b\u1ecb s\u1ee9a","b\u1ecb \u0111\u1ed1t","c\u1ea7u gai","nhum \u0111\xe2m","\u0111i\u1ec7n gi\u1eadt","say n\u1eafng","b\u1ecb b\u1ecfng","t\xe9 xe","ng\xe3 xe","\u0111\u1ee5ng xe","t\xf4ng xe","b\xe1c s\u0129","bi\xean ph\xf2ng","g\u1eb7p n\u1ea1n","b\u1ecb tr\xf4i","tr\xf4i d\u1ea1t","ch\xecm t\xe0u","t\xe0u ch\xecm","b\u1ecb c\u01b0\u1edbp","b\u1ecb tr\u1ed9m","b\u1ecb \u0111\xe1nh","b\u1ecb h\xe0nh hung","b\u1ecb \u0111e d\u1ecda"]),x.s)
B.ox=new C.no(5,"emergency")
B.amU=A.a(w(["sos","emergency","emergencies","emergency numbers","ambulance","hospital","doctor","police","accident","drowning","fire","missing person","rescue","fainted","unconscious","bleeding","cannot breathe","can t breathe","seizure","heart attack","stroke","snake bite","jellyfish","stung","broken leg","broken arm","heat stroke","food poisoning","crashed","robbed","attacked","sinking","border guard","coast guard"]),x.s)
B.aQe=new A.dO("",D.p,B.amU)
B.a6x=new C.dK(B.a8P,"",B.ox,null,"/account",D.p,B.aQe,D.p,D.p,"","",null,B.ax,null,null,!1)
B.akj=A.a(w(["quy\u1ec1n ri\xeang t\u01b0","ri\xeang t\u01b0","d\u1eef li\u1ec7u c\xe1 nh\xe2n","d\u1eef li\u1ec7u c\u1ee7a t\xf4i","\u0111i\u1ec1u kho\u1ea3n","b\u1ea3o m\u1eadt","xo\xe1 d\u1eef li\u1ec7u","x\xf3a d\u1eef li\u1ec7u"]),x.s)
B.arh=A.a(w(["C\xe1ch d\xf9ng app"]),x.s)
B.afb=A.a(w(["How to use the app"]),x.s)
B.ap7=A.a(w(["privacy","personal data","my data","terms","delete my data","delete data"]),x.s)
B.aPZ=new A.dO("You can use the app without an account. Your location is only used on your phone. It is not saved or sent. The app has no ads and does not sell data.\n\nThe Privacy and terms page shows what the app keeps and where, and has a button to delete the data on this phone.",B.afb,B.ap7)
B.a6k=new C.dK(B.akj,"D\xf9ng app kh\xf4ng c\u1ea7n t\xe0i kho\u1ea3n. V\u1ecb tr\xed ch\u1ec9 d\xf9ng tr\xean m\xe1y b\u1ea1n, kh\xf4ng l\u01b0u v\xe0 kh\xf4ng g\u1eedi \u0111i. App kh\xf4ng qu\u1ea3ng c\xe1o v\xe0 kh\xf4ng b\xe1n d\u1eef li\u1ec7u.\n\nTrang Quy\u1ec1n ri\xeang t\u01b0 v\xe0 \u0111i\u1ec1u kho\u1ea3n ghi r\xf5 app gi\u1eef g\xec, \u1edf \u0111\xe2u, v\xe0 c\xf3 n\xfat \u0111\u1ec3 b\u1ea1n xo\xe1 d\u1eef li\u1ec7u tr\xean m\xe1y n\xe0y.",null,null,"/privacy",B.arh,B.aPZ,D.p,D.p,"","",null,B.ax,null,null,!1)
B.apf=A.a(w(["c\xe1ch d\xf9ng","c\xe1ch d\xf9ng app","h\u01b0\u1edbng d\u1eabn","tr\u1ee3 gi\xfap","s\u1eed d\u1ee5ng app","d\xf9ng app"]),x.s)
B.aqn=A.a(w(["\u0110\u1eb7t chu\xf4ng nh\u1eafc","D\xf9ng app khi m\u1ea5t m\u1ea1ng","M\u1ea5t \u0111\u1ed3 th\xec sao?"]),x.s)
B.aoo=A.a(w(["Set a reminder","Use the app offline","I lost something"]),x.s)
B.aiN=A.a(w(["how to use","how to use the app","use the app","using the app","help","guide to the app"]),x.s)
B.aQt=new A.dO("The Help page shows how to use each feature, with a button that opens it: setting a reminder for the port, using the app offline, directions, splitting costs and the audio guides.\n\nIt also explains what to do if you lose something, your rental breaks down or the ferries stop.",B.aoo,B.aiN)
B.a6D=new C.dK(B.apf,"Trang Tr\u1ee3 gi\xfap ch\u1ec9 c\xe1ch d\xf9ng t\u1eebng ch\u1ee9c n\u0103ng, k\xe8m n\xfat m\u1edf th\u1eb3ng: \u0111\u1eb7t chu\xf4ng nh\u1eafc gi\u1edd ra c\u1ea3ng, d\xf9ng khi m\u1ea5t m\u1ea1ng, ch\u1ec9 \u0111\u01b0\u1eddng, chia ti\u1ec1n, nghe thuy\u1ebft minh.\n\n\u1ede \u0111\xf3 c\u0169ng c\xf3 c\xe1ch x\u1eed l\xfd khi m\u1ea5t \u0111\u1ed3, h\u1ecfng xe ho\u1eb7c t\xe0u ng\u1eebng.",null,null,"/help",B.aqn,B.aQt,D.p,D.p,"","",null,B.ax,null,null,!1)
B.afL=A.a(w(["x\u0103ng","\u0111\u1ed5 x\u0103ng","c\xe2y x\u0103ng"]),x.s)
B.abC=A.a(w(["Thu\xea xe m\xe1y \u1edf \u0111\xe2u?"]),x.s)
B.a9J=A.a(w(["Where can I rent a motorbike?"]),x.s)
B.ars=A.a(w(["gas","petrol","fuel","gas station","petrol station"]),x.s)
B.aQy=new A.dO("",B.a9J,B.ars)
B.a6f=new C.dK(B.afL,"",null,null,"/map?point=util_fuel",B.abC,B.aQy,D.p,D.p,"","",C.bQJ(),B.ax,null,null,!1)
B.akP=A.a(w(["ATM","r\xfat ti\u1ec1n","ng\xe2n h\xe0ng","ti\u1ec1n m\u1eb7t","qu\u1eb9t th\u1ebb","th\u1ebb t\xedn d\u1ee5ng","\u0111\u1ed5i ti\u1ec1n","chuy\u1ec3n kho\u1ea3n"]),x.s)
B.agb=A.a(w(["atm","atms","withdraw","bank","banks","cash","money exchange","exchange money","credit card","cards"]),x.s)
B.aPU=new A.dO("Agribank has a branch and an ATM on the main island. The ATM sometimes runs out of money, mostly on weekends and holidays.\n\nBring enough cash for the whole trip, especially if you go to \u0110\u1ea3o B\xe9. Some places only take cash.",B.C1,B.agb)
B.a6q=new C.dK(B.akP,"Agribank c\xf3 chi nh\xe1nh v\xe0 c\xe2y ATM tr\xean \u0110\u1ea3o L\u1edbn. M\xe1y c\xf3 l\xfac h\u1ebft ti\u1ec1n, nh\u1ea5t l\xe0 cu\u1ed1i tu\u1ea7n v\xe0 d\u1ecbp l\u1ec5.\n\nN\xean mang \u0111\u1ee7 ti\u1ec1n m\u1eb7t cho c\u1ea3 chuy\u1ebfn, nh\u1ea5t l\xe0 khi sang \u0110\u1ea3o B\xe9. C\xf3 n\u01a1i ch\u1ec9 nh\u1eadn ti\u1ec1n m\u1eb7t.",null,null,"/handbook",B.Cc,B.aPU,D.p,D.p,"","",null,B.ax,null,null,!1)
B.Cd=A.a(w([B.a6i,B.a6s,B.a6A,B.a6C,B.a6o,B.a6e,B.a6j,B.a6n,B.a6c,B.a6m,B.a6w,B.a6l,B.a6r,B.a6p,B.a6g,B.a6z,B.a6t,B.a6d,B.a6u,B.a6v,B.a6y,B.a6h,B.a6B,B.a6x,B.a6k,B.a6D,B.a6f,B.a6q]),x.b)
B.amt=A.a(w(["Where is the hospital?","What if I am stuck on the island?"]),x.s)
B.amx=A.a(w(["L\u1ecbch t\xe0u h\xf4m nay","Mua v\xe9 t\xe0u \u1edf \u0111\xe2u?"]),x.s)
B.amz=A.a(w(["M\xf9a t\u1ecfi khi n\xe0o?","Ru\u1ed9ng t\u1ecfi"]),x.s)
B.amC=A.a(w(["\u0110\u1ec9nh Th\u1edbi L\u1edbi","Gi\u1ebfng Ti\u1ec1n"]),x.s)
B.amE=A.a(w(["B\u1ec7nh vi\u1ec7n \u1edf \u0111\xe2u?","K\u1eb9t l\u1ea1i \u0111\u1ea3o th\xec sao?"]),x.s)
B.amH=A.a(w(["Ch\xf9a n\xe0o n\xean \u0111i?","M\u1eb7c g\xec khi v\xe0o ch\xf9a?"]),x.s)
B.amN=A.a(w(["how many days","what to do in one day","what to do in 1 day","what to do in 2 days","what to do in two days","day trip","itinerary","itineraries","sample plan","1 day","2 days","3 days","one day","two days","three days","days do i need","how long should i stay","how long should we stay","how long to stay","how long do i need"]),x.s)
B.amS=A.a(w(["Is it crowded?","When is the best season?"]),x.s)
B.amW=A.a(w(["B\u1ec7nh vi\u1ec7n \u1edf \u0111\xe2u?","C\xe1ch d\xf9ng app"]),x.s)
B.amZ=A.a(w(["S\u1eafp t\u1edbi c\xf3 l\u1ec5 h\u1ed9i g\xec?","L\u0103ng T\xe2n"]),x.s)
B.an0=A.a(w(["Emergency numbers","Is it safe to travel alone?"]),x.s)
B.an1=A.a(w(["/home"]),x.s)
B.an2=A.a(w(["Thu\xea xe m\xe1y \u1edf \u0111\xe2u?","C\xf3 xe \u0111i\u1ec7n kh\xf4ng?","\u0110\u1ed5 x\u0103ng \u1edf \u0111\xe2u?"]),x.s)
B.an3=A.a(w(["What should I pack?","Use the app offline"]),x.s)
B.an5=A.a(w(["/booking?seg=eat"]),x.s)
B.an6=A.a(w(["/booking?seg=tau"]),x.s)
B.anh=A.a(w(["Where can I rent a motorbike?","Electric cart","Where can I get gas?"]),x.s)
B.anj=A.a(w(["M\u1eb7c g\xec khi v\xe0o ch\xf9a?","C\u1ea7n mang theo g\xec?"]),x.s)
B.ank=A.a(w(["Emergency numbers","Ferry times today"]),x.s)
B.Ch=A.a(w(["B\u1ec7nh vi\u1ec7n \u1edf \u0111\xe2u?","C\u1ea7n mang theo g\xec?"]),x.s)
B.anx=A.a(w(["Weather today","\u0110\u1ea3o B\xe9 tour"]),x.s)
B.anD=A.a(w(["C\u1ea7n mang theo g\xec?","Ch\u1ee3 \u1edf \u0111\xe2u?"]),x.s)
B.anO=A.a(w(["How do I get to \u0110\u1ea3o B\xe9?","H\xf2n M\xf9 Cu"]),x.s)
B.anT=A.a(w(["Ferry times today","Places to stay","How much will it cost in total?"]),x.s)
B.Ck=A.a(w(["Ch\u1ed7 \u1edf tr\xean \u0111\u1ea3o","Thu\xea xe m\xe1y \u1edf \u0111\xe2u?"]),x.s)
B.anV=A.a(w(["Qu\xe1n h\u1ea3i s\u1ea3n","\u0110\u1eb7c s\u1ea3n n\xe0o n\xean mua?"]),x.s)
B.anW=A.a(w(["\u0110i \u0110\u1ea3o B\xe9 b\u1eb1ng g\xec?","\u0110\u1ea3o B\xe9 c\xf3 g\xec ch\u01a1i?"]),x.s)
B.anX=A.a(w(["Ferry times today","Can I change my ticket?"]),x.s)
B.Cm=A.a(w(["Emergency numbers","What should I pack?"]),x.s)
B.Cn=A.a(w(["L\u1ecbch t\xe0u h\xf4m nay","M\xf9a n\xe0o \u0111\u1eb9p nh\u1ea5t?"]),x.s)
B.ao4=A.a(w(["How do I get to \u0110\u1ea3o B\xe9?","What is there to do on \u0110\u1ea3o B\xe9?"]),x.s)
B.ao5=A.a(w(["\u0110i \u0110\u1ea3o B\xe9 b\u1eb1ng g\xec?","Qu\xe1n h\u1ea3i s\u1ea3n"]),x.s)
B.ao8=A.a(w(["Weather today","How do I get to \u0110\u1ea3o B\xe9?"]),x.s)
B.ao9=A.a(w(["Ferry times today","How do I buy a ferry ticket?"]),x.s)
B.aod=A.a(w(["Mua g\xec l\xe0m qu\xe0?","L\u1eb7n ng\u1eafm san h\xf4"]),x.s)
B.aoj=A.a(w(["C\xe1ch d\xf9ng app","App n\xe0y c\u1ee7a ai?"]),x.s)
B.aol=A.a(w(["Ferry times today","Plan 1 day"]),x.s)
B.aom=A.a(w(["Gi\u1ebfng X\xf3 La","Hang C\xe2u"]),x.s)
B.aow=A.a(w(["\u0110i \u0110\u1ea3o B\xe9 b\u1eb1ng g\xec?","Th\u1eddi ti\u1ebft h\xf4m nay"]),x.s)
B.aoz=A.a(w(["\u0110i v\xf2ng \u0111\u1ea3o bao xa?","Thu\xea xe m\xe1y \u1edf \u0111\xe2u?"]),x.s)
B.aoG=A.a(w(["Ho\xe0ng Sa fleet","How was the island formed?"]),x.s)
B.aoH=A.a(w(["Ferry times today","Any news?","How to use the app"]),x.s)
B.aoI=A.a(w(["L\u0103ng T\xe2n","Ferry times today"]),x.s)
B.aoS=A.a(w(["How long is the ferry ride?","Ferry times today"]),x.s)
B.aoY=A.a(w(["What time is sunset?","What dishes should I try?"]),x.s)
B.ap4=A.a(w(["Xo\xe1 t\xe0i kho\u1ea3n","C\xe1ch d\xf9ng app"]),x.s)
B.ap5=A.a(w(["\u0110\u1ed9i Ho\xe0ng Sa l\xe0 g\xec?","\u0110\u1ea3o h\xecnh th\xe0nh th\u1ebf n\xe0o?"]),x.s)
B.ap8=A.a(w(["L\u1ecbch t\xe0u h\xf4m nay","L\u1eadp l\u1ecbch 1 ng\xe0y"]),x.s)
B.Cq=A.a(w(["S\u1ed1 kh\u1ea9n c\u1ea5p","C\u1ea7n mang theo g\xec?"]),x.s)
B.apg=A.a(w(["What is there to do on \u0110\u1ea3o B\xe9?","How do I get to \u0110\u1ea3o B\xe9?"]),x.s)
B.Cr=A.a(w(["Does the app track me?","How to use the app"]),x.s)
B.Cs=A.a(w(["Ferry times today","What if I am stuck on the island?"]),x.s)
B.ue=A.a(w(["Where can I buy garlic?","How do I know real L\xfd S\u01a1n garlic?"]),x.s)
B.apt=A.a(w(["Ru\u1ed9ng t\u1ecfi","M\xf9a t\u1ecfi khi n\xe0o?"]),x.s)
B.apv=A.a(w(["Ch\u1ee3 \u1edf \u0111\xe2u?","Mang h\u1ea3i s\u1ea3n kh\xf4 l\xean m\xe1y bay \u0111\u01b0\u1ee3c kh\xf4ng?"]),x.s)
B.uf=A.a(w(["C\xf3 xe \u0111i\u1ec7n kh\xf4ng?","Thu\xea xe m\xe1y \u1edf \u0111\xe2u?"]),x.s)
B.apw=A.a(w(["L\u1ecbch t\xe0u h\xf4m nay"]),x.s)
B.fr=A.a(w(["L\u1ec5 h\u1ed9i tr\xean \u0111\u1ea3o","L\u1ecbch t\xe0u h\xf4m nay"]),x.s)
B.apC=A.a(w(["What should I pack?","Where is the market?"]),x.s)
B.apD=A.a(w(["L\u1eb7n ng\u1eafm san h\xf4","Th\u1eddi ti\u1ebft h\xf4m nay"]),x.s)
B.apE=A.a(w(["What if I am stuck on the island?","Ferry times today"]),x.s)
B.aRB=new A.vH(["Gi\u1ed7 T\u1ed5 H\xf9ng V\u01b0\u01a1ng","H\xf9ng Kings Day","gi\u1ed7 t\u1ed5|h\xf9ng v\u01b0\u01a1ng","hung kings|hung king",10,3])
B.aRE=new A.vH(["T\u1ebft \u0110oan Ng\u1ecd","\u0110oan Ng\u1ecd festival","\u0111oan ng\u1ecd|gi\u1ebft s\xe2u b\u1ecd","doan ngo",5,5])
B.aRD=new A.vH(["L\u1ec5 Vu Lan","Vu Lan","vu lan|x\xe1 t\u1ed9i vong nh\xe2n","vu lan",15,7])
B.aRC=new A.vH(["Trung thu","Mid-Autumn Festival","trung thu","mid autumn|moon festival",15,8])
B.aRA=new A.vH(["\xd4ng C\xf4ng \xf4ng T\xe1o","Kitchen Gods Day","\xf4ng t\xe1o|\xf4ng c\xf4ng|\u0111\u01b0a \xf4ng t\xe1o","kitchen gods|kitchen god",23,12])
B.apG=A.a(w([B.aRB,B.aRE,B.aRD,B.aRC,B.aRA]),A.a5("q<+(h,h,h,h,k,k)>"))
B.apM=A.a(w(["S\u1ed1 kh\u1ea9n c\u1ea5p","L\u1ecbch t\xe0u h\xf4m nay"]),x.s)
B.apQ=A.a(w(["Snorkeling","How do I get to \u0110\u1ea3o B\xe9?"]),x.s)
B.apU=A.a(w(["Ch\u1ed7 \u1edf tr\xean \u0110\u1ea3o B\xe9","Ph\xf2ng r\u1ebb nh\u1ea5t","Thu\xea xe m\xe1y \u1edf \u0111\xe2u?"]),x.s)
B.apV=A.a(w(["What should I pack?","Is there electricity?"]),x.s)
B.apX=A.a(w(["\u0110\u1ea3o B\xe9 tour","Places to stay on \u0110\u1ea3o B\xe9","Weather today"]),x.s)
B.apY=A.a(w(["L\u1eb7n ng\u1eafm san h\xf4","Mua g\xec l\xe0m qu\xe0?"]),x.s)
B.aq5=A.a(w(["How do I get to \u0110\u1ea3o B\xe9?","Plan a two-day trip with one overnight stay","Find stays on \u0110\u1ea3o L\u1edbn"]),x.s)
B.Cu=A.a(w(["Ferry times today","When is the best season?"]),x.s)
B.aq8=A.a(w(["Mua t\u1ecfi \u1edf \u0111\xe2u?","T\u1ecfi c\xf4 \u0111\u01a1n l\xe0 g\xec?"]),x.s)
B.aqd=A.a(w(["\u0110\u1ed5 x\u0103ng \u1edf \u0111\xe2u?","\u0110i v\xf2ng \u0111\u1ea3o bao xa?","C\xf3 c\u1ea7n b\u1eb1ng l\xe1i kh\xf4ng?"]),x.s)
B.aqi=A.a(w(["Places to stay","Seafood restaurants"]),x.s)
B.aqm=A.a(w(["How far around the island?","Where can I rent a motorbike?"]),x.s)
B.aqu=A.a(w(["K\u1eb9t l\u1ea1i \u0111\u1ea3o th\xec sao?","L\u1ecbch t\xe0u h\xf4m nay"]),x.s)
B.aqy=A.a(w(["An H\u1ea3i Communal House","Old name of the island"]),x.s)
B.aqE=A.a(w(["How to use the app","Are you a real person?"]),x.s)
B.ui=A.a(w(["Mua t\u1ecfi \u1edf \u0111\xe2u?","Mua g\xec l\xe0m qu\xe0?"]),x.s)
B.aqI=A.a(w(["Places to eat on the main island","What dishes should I try?"]),x.s)
B.aqQ=A.a(w(["Gi\xe1p","\u1ea4t","B\xednh","\u0110inh","M\u1eadu","K\u1ef7","Canh","T\xe2n","Nh\xe2m","Qu\xfd"]),x.s)
B.aqR=A.a(w(["Electric cart","Emergency numbers"]),x.s)
B.aqU=A.a(w(["How much is the ferry ticket?","Luggage on the ferry","What if I am stuck on the island?"]),x.s)
B.aqX=A.a(w(["Th\u1edbi L\u1edbi Peak","Gi\u1ebfng Ti\u1ec1n"]),x.s)
B.ar_=A.a(w(["Ch\u1ee3 \u1edf \u0111\xe2u?","L\xe0m sao bi\u1ebft t\u1ecfi L\xfd S\u01a1n th\u1eadt?"]),x.s)
B.ar0=A.a(w(["What should I buy to take home?","Snorkeling"]),x.s)
B.ar1=A.a(w(["How do I get to \u0110\u1ea3o B\xe9?","When is the best season?"]),x.s)
B.ar3=A.a(w(["L\u1ecbch t\xe0u h\xf4m nay","\u0110\u1ed5i v\xe9 th\u1ebf n\xe0o?"]),x.s)
B.ar2=A.a(w(["Weather today","Snorkeling"]),x.s)
B.ar7=A.a(w(["L\u1ecbch t\xe0u h\xf4m nay","Mua v\xe9 t\xe0u \u1edf \u0111\xe2u?","H\xe0nh l\xfd l\xean t\xe0u"]),x.s)
B.ar8=A.a(w(["Old name of the island","Who first settled the island?"]),x.s)
B.arg=A.a(w(["What dishes should I try?","What should I buy to take home?","Where can I rent a motorbike?"]),x.s)
B.aro=A.a(w(["Where can I buy garlic?","What is lonely garlic?"]),x.s)
B.arw=A.a(w(["\u0110i \u0110\u1ea3o B\xe9 b\u1eb1ng g\xec?"]),x.s)
B.arx=A.a(w(["Th\u1eddi ti\u1ebft h\xf4m nay","S\u1ed1 kh\u1ea9n c\u1ea5p"]),x.s)
B.arC=A.a(w(["Seafood restaurants","What should I buy to take home?"]),x.s)
B.arE=A.a(w(["Ferry times today","Plan 2 days","What should I see on the island?"]),x.s)
B.Cw=A.a(w(["Ch\xf9a Hang","Ch\xf9a \u0110\u1ee5c"]),x.s)
B.arF=A.a(w(["L\u1eb7n ng\u1eafm san h\xf4","\u0110i \u0110\u1ea3o B\xe9 b\u1eb1ng g\xec?"]),x.s)
B.aQl=new A.bb(B.kU,"homestay|kh\xe1ch s\u1ea1n|nh\xe0 ngh\u1ec9|t\u1ef1 n\u1ea5u|n\u1ea5u \u0103n|ph\xf2ng|ch\u1ed7 \u1edf|n\u01a1i \u1edf|ch\u1ed7 n\xe0o \u1edf|l\u01b0u tr\xfa|ch\u1ed7 ng\u1ee7|ng\u1ee7|ngh\u1ec9 \u0111\xeam|resort|nh\xe0 tr\u1ecd","homestay|homestays|hotel|hotels|room|rooms|places to stay|accommodation|hostel|resort")
B.aQu=new A.bb(B.kV,"qu\xe1n|qu\xe1n \u0103n|nh\xe0 h\xe0ng|\u0103n g\xec|\u0103n \u1edf|\u0103n u\u1ed1ng|h\u1ea3i s\u1ea3n|\u0103n s\xe1ng|\u0103n tr\u01b0a|\u0103n t\u1ed1i|qu\xe1n n\u01b0\u1edbc|c\xe0 ph\xea|cafe|b\xfan|ph\u1edf|ch\xe1o|l\u1ea9u|b\xe1nh x\xe8o|cua hu\u1ef3nh \u0111\u1ebf|qu\xe1n nh\u1eadu|tr\xe0 s\u1eefa|sinh t\u1ed1|\u0111\xf3i|\u0111\xf3i b\u1ee5ng|th\xe8m|kh\xe1t|kh\xe1t n\u01b0\u1edbc|u\u1ed1ng n\u01b0\u1edbc","restaurant|restaurants|eat|food|cafe|coffee|lunch|dinner|seafood|bubble tea|milk tea|smoothie|drinks|hungry|thirsty")
B.aPB=new A.bb(B.ov,"tour|l\u1eb7n|san h\xf4|c\xe2u c\xe1|c\xe2u m\u1ef1c","tour|tours|snorkel|snorkeling|diving|fishing")
B.aQc=new A.bb(B.ow,"thu\xea xe|xe m\xe1y|xe \u0111i\u1ec7n|thu\xea xe m\xe1y","motorbike|scooter|rent a bike|electric cart|rental")
B.arH=A.a(w([B.aQl,B.aQu,B.aPB,B.aQc]),A.a5("q<+(no,h,h)>"))
B.arK=A.a(w(["Ch\u1ed7 \u1edf tr\xean \u0111\u1ea3o","Qu\xe1n h\u1ea3i s\u1ea3n"]),x.s)
B.Cx=new C.no(7,"weather")
B.awb={"Tour \u0110\u1ea3o B\xe9":0,"\u0110\u1ea3o B\xe9 tour":1,"\u0110i \u0110\u1ea3o B\xe9 b\u1eb1ng g\xec?":2,"How do I get to \u0110\u1ea3o B\xe9?":3,"Th\u1eddi ti\u1ebft h\xf4m nay":4,"Weather today":5,"Gi\xe1 v\xe9 t\xe0u":6,"Ferry price":7}
B.bV=new C.f7(1,"boat")
B.cu=new C.f7(0,"ferry")
B.aub=new A.bs(B.awb,[B.j2,B.j2,B.bV,B.bV,B.j3,B.j3,B.cu,B.cu],A.a5("bs<h,f7>"))
B.awx={mot:0,hai:1,ba:2,bon:3,nam:4,one:5,two:6,three:7,four:8,five:9}
B.auo=new A.bs(B.awx,["1","2","3","4","5","1","2","3","4","5"],x.w)
B.awI={sight_tovo:0,sight_thoiloi:1,sight_daobe:2,sight_chuahang:3,sight_hangcau:4,sight_toi:5,sight_giengtien:6,sight_amlinhtu:7,sight_nhatrungbay:8}
B.auq=new A.bs(B.awI,["t\xf2 v\xf2|to vo|to vo gate","th\u1edbi l\u1edbi|\u0111\u1ec9nh th\u1edbi l\u1edbi|n\xfai th\u1edbi l\u1edbi|\u0111\u1ec9nh n\xfai l\u1eeda|l\xean n\xfai l\u1eeda|thoi loi|thoi loi peak|to the volcano|the volcano","\u0111\u1ea3o b\xe9|\u0111\u1ea3o nh\u1ecf|dao be|small island","ch\xf9a hang|chua hang|cave pagoda","hang c\xe2u|hang cau","ru\u1ed9ng t\u1ecfi|\u0111\u1ed3ng t\u1ecfi|c\xe1nh \u0111\u1ed3ng t\u1ecfi|v\u01b0\u1eddn t\u1ecfi|garlic fields|garlic field","gi\u1ebfng ti\u1ec1n|gieng tien","\xe2m linh t\u1ef1|am linh tu","nh\xe0 tr\u01b0ng b\xe0y|b\u1ea3o t\xe0ng|museum"],x.w)
B.awa={"gi\xeang":0,"ch\u1ea1p":1,gieng:2,chap:3,"t\u01b0":4}
B.Hz=new A.bs(B.awa,[1,12,1,12,4],x.I)
B.awQ={k:0,ko:1,kh:2,hok:3,hong:4,"h\xf4ng":5,hem:6,khum:7,dc:8,"\u0111c":9,"\u0111k":10,dk:11,"\u0111\u01b0\u01a1c":12,bn:13,bnh:14,bnhiu:15,nhiu:16,"nhi\xeau":17,"nhi\xeao":18,j:19,r:20,mik:21,mk:22,mjk:23,vs:24,cx:25,ng:26,nc:27,ntn:28,tn:29,bh:30,trc:31,lm:32,hnay:33,hn:34,"\u0111t":35,dt:36,"s\u0111t":37,sdt:38,phone:39,ks:40,hsty:41,ls:42,"can\xf4":43,cano:44,"m\u01b0\u1edbn":45,"b\u1ef1":46,"z\u1eady":47}
B.auz=new A.bs(B.awQ,["kh\xf4ng","kh\xf4ng","kh\xf4ng","kh\xf4ng","kh\xf4ng","kh\xf4ng","kh\xf4ng","kh\xf4ng","\u0111\u01b0\u1ee3c","\u0111\u01b0\u1ee3c","\u0111\u01b0\u1ee3c","\u0111\u01b0\u1ee3c","\u0111\u01b0\u1ee3c","bao nhi\xeau","bao nhi\xeau","bao nhi\xeau","bao nhi\xeau","bao nhi\xeau","bao nhi\xeau","g\xec","r\u1ed3i","m\xecnh","m\xecnh","m\xecnh","v\u1edbi","c\u0169ng","ng\u01b0\u1eddi","n\u01b0\u1edbc","nh\u01b0 th\u1ebf n\xe0o","th\u1ebf n\xe0o","bao gi\u1edd","tr\u01b0\u1edbc","l\xe0m","h\xf4m nay","h\xf4m nay","\u0111i\u1ec7n tho\u1ea1i","\u0111i\u1ec7n tho\u1ea1i","s\u1ed1 \u0111i\u1ec7n tho\u1ea1i","s\u1ed1 \u0111i\u1ec7n tho\u1ea1i","\u0111i\u1ec7n tho\u1ea1i","kh\xe1ch s\u1ea1n","homestay","l\xfd s\u01a1n","ca n\xf4","ca n\xf4","thu\xea","to","v\u1eady"],x.w)
B.awq={stay:0,eat:1,bike:2,tour:3}
B.aRf=new A.ex(["pool|swimming pool","c\xf3 b\u1ec3 b\u01a1i","with a pool","b\u1ec3 b\u01a1i","h\u1ed3 b\u01a1i|b\u1ec3 b\u01a1i"])
B.aRc=new A.ex(["breakfast","c\xf3 b\u1eefa s\xe1ng","with breakfast","b\u1eefa s\xe1ng","b\u1eefa s\xe1ng|\u0103n s\xe1ng"])
B.aRo=new A.ex(["sea view|ocean view|beachfront|by the sea|near the beach|by the beach","nh\xecn ra bi\u1ec3n ho\u1eb7c s\xe1t bi\u1ec3n","with a sea view or by the sea","view bi\u1ec3n|h\u01b0\u1edbng bi\u1ec3n|s\xe1t bi\u1ec3n","view bi\u1ec3n|s\xe1t bi\u1ec3n|g\u1ea7n bi\u1ec3n|nh\xecn ra bi\u1ec3n|h\u01b0\u1edbng bi\u1ec3n|ng\u1eafm bi\u1ec3n|view \u0111\u1eb9p"])
B.aRr=new A.ex(["near the port|near port|close to the port","g\u1ea7n c\u1ea3ng","near the port","g\u1ea7n c\u1ea3ng","g\u1ea7n c\u1ea3ng|c\u1ea1nh c\u1ea3ng|g\u1ea7n b\u1ebfn"])
B.aRe=new A.ex(["near the market","g\u1ea7n ch\u1ee3","near the market","ch\u1ee3","g\u1ea7n ch\u1ee3"])
B.aRd=new A.ex(["pick up|pickup","c\xf3 \u0111\xf3n \u1edf c\u1ea3ng","with port pick-up","\u0111\xf3n c\u1ea3ng","\u0111\xf3n c\u1ea3ng|\u0111\u01b0a \u0111\xf3n|\u0111\xf3n kh\xe1ch"])
B.aRy=new A.ex(["quiet","y\xean t\u0129nh","in a quiet spot","y\xean t\u0129nh","y\xean t\u0129nh"])
B.aRz=new A.ex(["air con|air conditioning|aircon","c\xf3 \u0111i\u1ec1u h\xf2a","with air conditioning","\u0111i\u1ec1u h\xf2a","m\xe1y l\u1ea1nh|\u0111i\u1ec1u h\xf2a"])
B.aRa=new A.ex(["bungalow|bungalows","ki\u1ec3u bungalow","with bungalows","bungalow","bungalow"])
B.aRq=new A.ex(["kitchen|laundry|washing machine","c\xf3 b\u1ebfp ho\u1eb7c m\xe1y gi\u1eb7t","with a kitchen or laundry","b\u1ebfp|m\xe1y gi\u1eb7t","gi\u1eb7t \u0111\u1ed3|m\xe1y gi\u1eb7t|b\u1ebfp|n\u1ea5u \u0103n|t\u1ef1 n\u1ea5u"])
B.aRk=new A.ex(["family","h\u1ee3p v\u1edbi gia \u0111\xecnh","good for families","gia \u0111\xecnh","gia \u0111\xecnh|\u0111\xf4ng ng\u01b0\u1eddi"])
B.ac8=A.a(w([B.aRf,B.aRc,B.aRo,B.aRr,B.aRe,B.aRd,B.aRy,B.aRz,B.aRa,B.aRq,B.aRk]),x.d)
B.aRx=new A.ex(["snails|snail|shellfish","c\xf3 m\xf3n \u1ed1c","with sea snails","\u1ed1c","qu\xe1n \u1ed1c|\u0103n \u1ed1c|\u1ed1c"])
B.aRv=new A.ex(["rice","b\xe1n c\u01a1m","with rice meals","c\u01a1m","c\u01a1m|qu\xe1n c\u01a1m|c\u01a1m tr\u01b0a"])
B.aRg=new A.ex(["coffee|cafe|cafes|bubble tea|milk tea|smoothie|smoothies|juice|drinks","b\xe1n n\u01b0\u1edbc u\u1ed1ng","with drinks","tr\xe0 s\u1eefa|sinh t\u1ed1|c\xe0 ph\xea","c\xe0 ph\xea|cafe|caf\xea|coffee|tr\xe0 s\u1eefa|sinh t\u1ed1|n\u01b0\u1edbc \xe9p|qu\xe1n n\u01b0\u1edbc|u\u1ed1ng g\xec|\u0111\u1ed3 u\u1ed1ng|gi\u1ea3i kh\xe1t"])
B.aRl=new A.ex(["garlic salad","c\xf3 g\u1ecfi t\u1ecfi","with garlic salad","g\u1ecfi t\u1ecfi","g\u1ecfi t\u1ecfi"])
B.aRi=new A.ex(["noodles|noodle|pho|hotpot|chicken|beef|ice cream|pizza|burger","c\xf3 m\xf3n n\xe0y","with this dish","b\xfan|ph\u1edf|b\xe1nh x\xe8o|l\u1ea9u","b\xfan|ph\u1edf|m\xec qu\u1ea3ng|h\u1ee7 ti\u1ebfu|b\xe1nh m\xec|b\xe1nh x\xe8o|b\xe1nh canh|l\u1ea9u|g\xe0|v\u1ecbt|b\xf2|ch\xe8|kem|hu\u1ef3nh \u0111\u1ebf"])
B.aRn=new A.ex(["porridge|congee","c\xf3 ch\xe1o","with rice porridge","ch\xe1o","ch\xe1o"])
B.aRp=new A.ex(["seaweed","c\xf3 rong bi\u1ec3n","with seaweed dishes","rong bi\u1ec3n|rau c\xe2u","rong bi\u1ec3n|g\u1ecfi rong|rau c\xe2u"])
B.aRj=new A.ex(["seafood|fish|squid|shrimp|lobster","c\xf3 h\u1ea3i s\u1ea3n","with seafood","h\u1ea3i s\u1ea3n","h\u1ea3i s\u1ea3n|\u0111\u1ed3 bi\u1ec3n|t\xf4m|m\u1ef1c|cua|c\xe1|gh\u1eb9|nhum|s\xf2|s\xf2 \u0111i\u1ec7p|qu\xe1n nh\u1eadu|nh\u1eadu"])
B.aRm=new A.ex(["sea view|view|ocean view","nh\xecn ra bi\u1ec3n","with a sea view","view bi\u1ec3n","view bi\u1ec3n|view \u0111\u1eb9p|view|nh\xecn ra bi\u1ec3n|s\xe1t bi\u1ec3n|g\u1ea7n bi\u1ec3n"])
B.aR8=new A.ex(["near the market","g\u1ea7n ch\u1ee3","near the market","g\u1ea7n ch\u1ee3","g\u1ea7n ch\u1ee3"])
B.ar6=A.a(w([B.aRx,B.aRv,B.aRg,B.aRl,B.aRi,B.aRn,B.aRp,B.aRj,B.aRm,B.aR8]),x.d)
B.aRs=new A.ex(["deliver|delivery|bring it to the port","giao xe t\u1eadn c\u1ea3ng","that deliver to the port","giao t\u1eadn c\u1ea3ng|giao xe","giao xe|giao t\u1eadn|t\u1eadn c\u1ea3ng|t\u1eadn n\u01a1i|giao t\u1edbi"])
B.aR9=new A.ex(["electric|electric cart|electric car|driver|cannot ride|can t ride|golf cart","c\xf3 t\xe0i x\u1ebf ch\u1edf","with a driver","xe \u0111i\u1ec7n","xe \u0111i\u1ec7n|kh\xf4ng bi\u1ebft ch\u1ea1y|kh\xf4ng bi\u1ebft l\xe1i|kh\xf4ng ch\u1ea1y \u0111\u01b0\u1ee3c|t\xe0i x\u1ebf|c\xf3 ng\u01b0\u1eddi l\xe1i|kh\xf4ng bi\u1ebft \u0111i xe"])
B.aRb=new A.ex(["motorbike|motorbikes|scooter|scooters","c\xf3 xe m\xe1y","with motorbikes","xe m\xe1y","xe m\xe1y|xe honda|xe ga|xe s\u1ed1|xe tay ga|honda"])
B.a9H=A.a(w([B.aRs,B.aR9,B.aRb]),x.d)
B.aRu=new A.ex(["snorkel|snorkeling|snorkelling|dive|diving|scuba|coral","c\xf3 l\u1eb7n ng\u1eafm san h\xf4","with snorkelling or diving","l\u1eb7n|san h\xf4","l\u1eb7n|san h\xf4|b\xecnh h\u01a1i"])
B.aRt=new A.ex(["fishing","c\xf3 c\xe2u c\xe1","with fishing","c\xe2u c\xe1","c\xe2u c\xe1|c\xe2u m\u1ef1c"])
B.aRh=new A.ex(["around the island","\u0111i quanh \u0111\u1ea3o","around the island","v\xf2ng quanh","v\xf2ng quanh|quanh \u0111\u1ea3o|v\xf2ng \u0111\u1ea3o"])
B.aRw=new A.ex(["basket boat","c\xf3 thuy\u1ec1n th\xfang","with basket boats","thuy\u1ec1n th\xfang","thuy\u1ec1n th\xfang|th\xfang"])
B.acD=A.a(w([B.aRu,B.aRt,B.aRh,B.aRw]),x.d)
B.uF=new A.bs(B.awq,[B.ac8,B.ar6,B.a9H,B.acD],A.a5("bs<h,L<+en,label,labelEn,text,vi(h,h,h,h,h)>>"))
B.awi={shop_market:0,util_post:1,util_fuel:2,health_center:3,util_police:4,util_parking_thoiloi:5,port_daobe:6,sight_cang:7}
B.aKG=new A.c("ch\u1ee3|ch\u1ee3 huy\u1ec7n|ch\u1ee3 l\xfd s\u01a1n","market")
B.aEu=new A.c("b\u01b0u \u0111i\u1ec7n|vnpost","post office")
B.aML=new A.c("c\xe2y x\u0103ng|tr\u1ea1m x\u0103ng|c\u1eeda h\xe0ng x\u0103ng","gas station|petrol station")
B.aDi=new A.c("b\u1ec7nh vi\u1ec7n|trung t\xe2m y t\u1ebf|tr\u1ea1m y t\u1ebf|tr\u1ea1m x\xe1|qu\xe2n d\xe2n y|ph\xf2ng kh\xe1m","hospital|medical center|clinic")
B.aHU=new A.c("\u0111\u1ed3n c\xf4ng an|tr\u1ee5 s\u1edf c\xf4ng an|c\xf4ng an","police station|police")
B.aGO=new A.c("b\xe3i \u0111\u1ed7 xe th\u1edbi l\u1edbi|b\xe3i xe th\u1edbi l\u1edbi|\u0111\u1eadu xe th\u1edbi l\u1edbi","thoi loi parking")
B.aCZ=new A.c("c\u1ea7u t\xe0u \u0111\u1ea3o b\xe9|b\u1ebfn \u0111\u1ea3o b\xe9|c\u1ea3ng \u0111\u1ea3o b\xe9","dao be pier")
B.aB4=new A.c("c\u1ea3ng b\u1ebfn \u0111\xecnh|b\u1ebfn \u0111\xecnh|c\u1ea3ng l\xfd s\u01a1n|c\u1ea3ng|b\u1ebfn c\u1ea3ng|b\u1ebfn t\xe0u","ben dinh|ben dinh port|port|harbor|harbour|pier")
B.HG=new A.bs(B.awi,[B.aKG,B.aEu,B.aML,B.aDi,B.aHU,B.aGO,B.aCZ,B.aB4],A.a5("bs<h,+(h,h)>"))
B.awd={"\u0302":0,"\u0306":1,"\u031b":2}
B.awh={a:0,e:1,o:2}
B.auu=new A.bs(B.awh,["\xe2","\xea","\xf4"],x.w)
B.awt={a:0}
B.aus=new A.bs(B.awt,["\u0103"],x.w)
B.awL={o:0,u:1}
B.avB=new A.bs(B.awL,["\u01a1","\u01b0"],x.w)
B.avy=new A.bs(B.awd,[B.auu,B.aus,B.avB],A.a5("bs<h,aH<h,h>>"))
B.awv={mot:0,hai:1,ba:2,bon:3,nam:4,sau:5,bay:6,tam:7,chin:8,muoi:9,one:10,a:11,two:12,three:13,four:14,five:15,six:16,seven:17,eight:18,nine:19,ten:20}
B.oP=new A.bs(B.awv,[1,2,3,4,5,6,7,8,9,10,1,1,2,3,4,5,6,7,8,9,10],x.I)
B.aR3=new A.j4(["cao bao nhi\xeau","how high","how tall|how high|how big|how deep|how long|how wide|height|size|tall|high","cao|r\u1ed9ng|d\xe0i|s\xe2u|bao nhi\xeau m\xe9t|m\u1ea5y m\xe9t|di\u1ec7n t\xedch|bao l\u1edbn|to c\u1ee1 n\xe0o|l\u1edbn c\u1ee1 n\xe0o"])
B.aQP=new A.j4(["l\u1ecbch s\u1eed","history","history|how old|when was|who built|built|century|who is|who was|worship","l\u1ecbch s\u1eed|n\u0103m n\xe0o|x\xe2y|x\xe2y d\u1ef1ng|khi n\xe0o x\xe2y|bao nhi\xeau tu\u1ed5i|bao nhi\xeau n\u0103m|ai x\xe2y|c\xf3 t\u1eeb|t\u1eeb bao gi\u1edd|ngu\u1ed3n g\u1ed1c|th\u1ebf k\u1ef7|th\u1edd ai|th\u1edd g\xec|l\xe0 ai|tr\xf4ng coi"])
B.aQM=new A.j4(["truy\u1ec1n thuy\u1ebft","legend","legend|legends|story|myth|culture|folk","s\u1ef1 t\xedch|truy\u1ec1n thuy\u1ebft|huy\u1ec1n tho\u1ea1i|chuy\u1ec7n|c\xe2u chuy\u1ec7n|v\u0103n h\xf3a|linh thi\xeang|c\xfang|l\u1ec5"])
B.aQO=new A.j4(["h\xecnh th\xe0nh th\u1ebf n\xe0o","how was it formed","how was it formed|formed|geology|why","h\xecnh th\xe0nh|v\xec sao|t\u1ea1i sao|do \u0111\xe2u|t\u1ea1o n\xean|t\u1ea1o th\xe0nh|\u0111\u1ecba ch\u1ea5t|\u0111\xe1 g\xec"])
B.aR7=new A.j4(["c\xf3 g\xec","what to see","what to see|what is there|what can i see|what to do|special|worth","c\xf3 g\xec|ch\u01a1i g\xec|xem g\xec|\u0111\u1eb7c bi\u1ec7t|c\xf3 \u0111\u1eb9p|\u0111\u1eb9p kh\xf4ng|l\xe0m g\xec|n\u1ed5i b\u1eadt|th\xfa v\u1ecb"])
B.aR0=new A.j4(["n\xean \u0111i l\xfac n\xe0o","best time","best time|when should|when to|what time should","khi n\xe0o|l\xfac n\xe0o|th\u1eddi \u0111i\u1ec3m|bu\u1ed5i n\xe0o|m\u1ea5y gi\u1edd \u0111\u1eb9p|m\xf9a n\xe0o|gi\u1edd n\xe0o"])
B.aQB=new A.j4(["m\u1edf c\u1eeda m\u1ea5y gi\u1edd","opening hours","open|opening hours|close|closed|hours","m\u1edf c\u1eeda|\u0111\xf3ng c\u1eeda|gi\u1edd m\u1edf|gi\u1edd \u0111\xf3ng|m\u1ea5y gi\u1edd"])
B.aQE=new A.j4(["gi\xe1 v\xe9 v\xe0o","entrance fee","fee|entrance fee|ticket|tickets|free|how much|cost|price","v\xe9|gi\xe1 v\xe9|m\u1ea5t ti\u1ec1n|t\u1ed1n ti\u1ec1n|thu ph\xed|mi\u1ec5n ph\xed|bao nhi\xeau ti\u1ec1n|ph\xed|gi\xe1"])
B.aQF=new A.j4(["leo l\xean \u0111\u01b0\u1ee3c kh\xf4ng","can I climb","climb|go up|walk up|dangerous|safe|hike|allowed","leo|leo l\xean|tr\xe8o|l\xean \u0111\u01b0\u1ee3c|\u0111\u01b0\u1ee3c l\xean|l\xean \u0111\u1ec9nh|l\xean mi\u1ec7ng|l\xean tr\xean|c\u1ea5m|nguy hi\u1ec3m|an to\xe0n|c\u1ea5m leo|c\u1ea5m l\xean|sao c\u1ea5m|t\u1ea1i sao c\u1ea5m|v\xec sao c\u1ea5m|\u0111\xf3ng c\u1eeda r\u1ed3i|t\u1ea1m \u0111\xf3ng"])
B.aQV=new A.j4(["\u1edf \u0111\xe2u","where is","where|where is|location|address","\u1edf \u0111\xe2u|ch\u1ed7 n\xe0o|v\u1ecb tr\xed|n\u1eb1m \u1edf|khu n\xe0o|th\xf4n n\xe0o|l\xe0ng n\xe0o|\u0111\u1ecba ch\u1ec9"])
B.aQI=new A.j4(["\u0111\u01b0\u1eddng \u0111i th\u1ebf n\xe0o","how do I get to","how do i get to|how to get to|how can i get to|directions|way to|get there|navigate to","\u0111\u01b0\u1eddng \u0111\u1ebfn|\u0111\u01b0\u1eddng t\u1edbi|\u0111\u01b0\u1eddng \u0111i|\u0111\u01b0\u1eddng ra|\u0111\u01b0\u1eddng l\xean|ch\u1ec9 \u0111\u01b0\u1eddng|d\u1eabn \u0111\u01b0\u1eddng|\u0111i th\u1ebf n\xe0o|\u0111i nh\u01b0 th\u1ebf n\xe0o|\u0111i sao|\u0111i ki\u1ec3u g\xec|\u0111i b\u1eb1ng g\xec|ki\u1ec3u g\xec|c\xe1ch n\xe0o|b\u1eb1ng c\xe1ch n\xe0o|b\u1eb1ng g\xec|l\xe0m sao t\u1edbi|l\xe0m sao \u0111\u1ebfn|l\xe0m sao \u0111\u1ec3 t\u1edbi|l\xe0m sao \u0111\u1ec3 \u0111\u1ebfn|l\xe0m sao ra|t\u1edbi b\u1eb1ng c\xe1ch n\xe0o|\u0111i \u0111\u01b0\u1eddng n\xe0o"])
B.aQN=new A.j4(["bao xa","how far","how far|distance|far from","bao xa|c\xe1ch|c\xe1ch bao xa|m\u1ea5y km|bao nhi\xeau km|m\u1ea5y c\xe2y|m\u1ea5y c\xe2y s\u1ed1|xa kh\xf4ng|kho\u1ea3ng c\xe1ch|g\u1ea7n kh\xf4ng"])
B.aQz=new A.j4(["\u0111\u01b0\u1eddng c\xf3 kh\xf3 \u0111i kh\xf4ng","is the road steep","steep|road|by motorbike|ride up|drive up|walk to|on foot","d\u1ed1c|d\u1ed1c kh\xf4ng|c\xf3 d\u1ed1c|kh\xf3 \u0111i|d\u1ec5 \u0111i|\u0111i xe m\xe1y|b\u1eb1ng xe m\xe1y|ch\u1ea1y xe|xe m\xe1y l\xean|ch\u1ea1y l\xean|\u0111i b\u1ed9 l\xean|\u0111i b\u1ed9"])
B.aQD=new A.j4(["t\u1eafm \u0111\u01b0\u1ee3c kh\xf4ng","can I swim","swim|swimming","t\u1eafm|b\u01a1i|t\u1eafm bi\u1ec3n"])
B.uH=new A.aZ([B.xa,B.aR3,B.xb,B.aQP,B.xc,B.aQM,B.xd,B.aQO,B.qq,B.aR7,B.xe,B.aR0,B.qr,B.aQB,B.mm,B.aQE,B.qs,B.aQF,B.qt,B.aQV,B.ml,B.aQI,B.i9,B.aQN,B.qp,B.aQz,B.qo,B.aQD],A.a5("aZ<ib,+ask,askEn,en,vi(h,h,h,h)>"))
B.eY=new C.f7(9,"total")
B.ayb=new A.P(D.dX,B.xg,null)
B.aAd=new A.c("Kh\xf4ng t\u1eafm khi s\xf3ng cao tr\xean 1,5 m ho\u1eb7c c\xf3 c\u1edd \u0111\u1ecf.","Do not swim when waves are over 1.5 m or a red flag is up.")
B.aAf=new A.c("N\u01b0\u1edbc trong nh\u1ea5t l\xe0 quanh \u0110\u1ea3o B\xe9, v\xe0o m\xf9a bi\u1ec3n \xeam t\u1eeb th\xe1ng 3 \u0111\u1ebfn th\xe1ng 8. Sau m\u01b0a l\u1edbn ho\u1eb7c bi\u1ec3n \u0111\u1ed9ng th\xec n\u01b0\u1edbc \u0111\u1ee5c, c\xf3 khi r\xe1c tr\xf4i v\xe0o b\u1edd.\n\nM\xecnh ch\u01b0a c\xf3 s\u1ed1 \u0111o ch\u1ea5t l\u01b0\u1ee3ng n\u01b0\u1edbc.","The water is clearest around \u0110\u1ea3o B\xe9 in the calm season, March to August. After heavy rain or rough sea it turns cloudy, and some trash may wash ashore.\n\nI have no water quality figures.")
B.aAe=new A.c("gi\u1ea5y ph\xe9p cho kh\xe1ch n\u01b0\u1edbc ngo\xe0i","permits for foreign visitors")
B.aAm=new A.c("N\u0103m 2020, L\xfd S\u01a1n c\xf3 kho\u1ea3ng 18.900 ng\u01b0\u1eddi. H\u1ed3 s\u01a1 \u0111\xf4 th\u1ecb n\u0103m 2025 ghi h\u01a1n 25.800, t\xednh c\u1ea3 ng\u01b0\u1eddi \u0111\u1ebfn \u1edf t\u1ea1m. \u0110\u1ea3o B\xe9 c\xf3 kho\u1ea3ng 500 ng\u01b0\u1eddi.","In 2020 about 18,900 people lived on L\xfd S\u01a1n. A 2025 urban report counts over 25,800, including people who stay for a while. About 500 people live on \u0110\u1ea3o B\xe9.")
B.aAE=new A.c("H\u1ecfi gi\xe1 tr\u01b0\u1edbc khi l\xean xe.","Agree on the price before you get on.")
B.aAH=new A.c("\u1ede \u0110\u1ea3o B\xe9 c\xf3 n\u01a1i cho thu\xea \u0111\u1ed3 l\u1eb7n k\xe8m t\u1eafm n\u01b0\u1edbc ng\u1ecdt, kho\u1ea3ng 110.000\u0111 m\u1ed9t ng\u01b0\u1eddi. H\u1ecfi tr\u01b0\u1edbc c\xf3 ch\u1ed7 thay \u0111\u1ed3 kh\xf4ng.\n\nTr\xean \u0110\u1ea3o L\u1edbn m\xecnh ch\u01b0a c\xf3 \u0111\u1ecba ch\u1ec9 t\u1eafm n\u01b0\u1edbc ng\u1ecdt c\xf4ng c\u1ed9ng, b\u1ea1n h\u1ecfi qu\xe1n g\u1ea7n b\xe3i. N\u01b0\u1edbc ng\u1ecdt tr\xean \u0111\u1ea3o hi\u1ebfm, d\xf9ng ti\u1ebft ki\u1ec7m nh\xe9.","On \u0110\u1ea3o B\xe9 you can rent snorkeling gear with a fresh water shower, about 110,000 VND per person. Ask first if there is a place to change.\n\nI have no public shower listed on the main island, so ask a shop near the beach. Fresh water is scarce here, please use little.")
B.aAI=new A.c("M\u1ed7i qu\xe1n l\xe0m m\u1ed9t ki\u1ec3u. D\u1ecb \u1ee9ng \u0111\u1eadu ph\u1ed9ng th\xec h\u1ecfi tr\u01b0\u1edbc.","Every kitchen has its own way. Ask first if you are allergic to peanuts.")
B.aAL=new A.c("v\xe9 t\xe0u gi\u1ea3m gi\xe1","discounted ferry tickets")
B.Md=new A.c("B\u1ea1n h\u1ecfi n\u01a1i \u0111ang \u1edf, ng\u01b0\u1eddi tr\xean \u0111\u1ea3o s\u1ebd ch\u1ec9 nhanh nh\u1ea5t.","Ask the place where you stay. People on the island know best.")
B.aAQ=new A.c("H\u1ecfi r\xf5 ti\u1ec1n c\u1ecdc v\xe0 c\xe1ch hu\u1ef7 tr\u01b0\u1edbc khi chuy\u1ec3n ti\u1ec1n.","Ask about the deposit and cancellation before you pay.")
B.aAV=new A.c("N\xean \u0111\u1eb7t tr\u01b0\u1edbc, nh\u1ea5t l\xe0 cu\u1ed1i tu\u1ea7n, d\u1ecbp l\u1ec5 v\xe0 c\xe1c th\xe1ng 4 \u0111\u1ebfn 8. Ng\xe0y th\u01b0\u1eddng ngo\xe0i m\xf9a th\xec g\u1ecdi tr\u01b0\u1edbc m\u1ed9t hai h\xf4m l\xe0 \u0111\u01b0\u1ee3c.\n\nKhi g\u1ecdi, h\u1ecfi lu\xf4n: t\xe0u ngh\u1ec9 th\xec c\xf3 \u0111\u1ed5i ng\xe0y hay tr\u1ea3 c\u1ecdc kh\xf4ng.","Yes, mostly for weekends, holidays and April to August. On other weekdays a call one or two days ahead is enough.\n\nAsk on the phone if you can move the date or get the deposit back when the ferries stop.")
B.aB_=new A.c("Cua hu\u1ef3nh \u0111\u1ebf l\xe0 lo\u1ea1i cua bi\u1ec3n mai \u0111\u1ecf h\u1ed3ng, s\u1ed1ng \u1edf v\xf9ng n\u01b0\u1edbc s\xe2u, th\u1ecbt ch\u1eafc v\xe0 ng\u1ecdt. Ng\u01b0 d\xe2n L\xfd S\u01a1n th\u01b0\u1eddng \u0111\xe1nh b\u1eaft \u0111\u01b0\u1ee3c nhi\u1ec1u t\u1eeb sau T\u1ebft \u0111\u1ebfn kho\u1ea3ng th\xe1ng 3 \xe2m l\u1ecbch.\n\nGi\xe1 cao v\xe0 \u0111\u1ed5i theo ng\xe0y. H\u1ecfi gi\xe1 m\u1ed9t kg tr\u01b0\u1edbc khi g\u1ecdi, v\xe0 c\xe2n tr\u01b0\u1edbc m\u1eb7t.","Hu\u1ef3nh \u0111\u1ebf crab is a reddish-pink crab from deep water with firm, sweet meat. Fishermen here catch most of it from after T\u1ebft to about the 3rd lunar month.\n\nIt is expensive and the price changes daily. Ask the price per kilo first and have it weighed in front of you.")
B.aB0=new A.c("\u0110\u1ec3 t\u1ecfi, h\xe0nh kh\xf4 \u1edf n\u01a1i tho\xe1ng, m\xe1t, tr\xe1nh n\u1eafng. Cho v\xe0o t\xfai l\u01b0\u1edbi ho\u1eb7c r\u1ed5, kh\xf4ng bu\u1ed9c k\xedn trong t\xfai ni l\xf4ng v\xe0 kh\xf4ng \u0111\u1ec3 ch\u1ed7 \u1ea9m.\n\nL\u1ea5y ra c\u1ee7 m\u1ed1c, c\u1ee7 m\u1ec1m \u0111\u1ec3 kh\u1ecfi l\xe2y. T\u1ecfi \u0111en, r\u01b0\u1ee3u t\u1ecfi th\xec xem c\xe1ch gi\u1eef ghi tr\xean bao b\xec.","Keep garlic and shallots dry, cool and out of the sun, in a net bag or a basket. Do not seal them in plastic or leave them in a damp place.\n\nTake out soft or mouldy bulbs. For black garlic and garlic wine, follow the label.")
B.aB1=new A.c("Tr\xean \u0111\u1ea3o kh\xe1ch th\u01b0\u1eddng \u0111i xe m\xe1y, ho\u1eb7c xe \u0111i\u1ec7n c\xf3 t\xe0i x\u1ebf n\u1ebfu \u0111i \u0111\xf4ng ng\u01b0\u1eddi.","Most visitors ride motorbikes, or take the electric cart with a driver if they are a group.")
B.aB2=new A.c("Nhi\u1ec1u ng\u01b0\u1eddi mua h\u1ea3i s\u1ea3n mang v\u1ec1. Nh\u1edd n\u01a1i b\xe1n \u0111\xf3ng th\xf9ng x\u1ed1p k\xedn v\u1edbi \u0111\xe1, d\xe1n b\u0103ng keo k\u1ef9 \u0111\u1ec3 kh\xf4ng ch\u1ea3y n\u01b0\u1edbc.\n\nM\xecnh ch\u01b0a c\xf3 quy \u0111\u1ecbnh ri\xeang c\u1ee7a t\xe0u cho h\xe0ng t\u01b0\u01a1i. B\u1ea1n h\u1ecfi c\u1ea3ng v\u1ec1 th\xf9ng h\xe0ng v\xe0 ph\xed tr\u01b0\u1edbc khi mua nhi\u1ec1u.","Many people take seafood home. Ask the seller to pack it in a sealed foam box with ice, taped well so that it does not leak.\n\nI do not have the ferry rule for fresh goods. Ask the port about boxes and fees before you buy a lot.")
B.aB5=new A.c("N\u01b0\u1edbc m\u1eafm, r\u01b0\u1ee3u, \u0111\u1ed3 n\u1eb7ng m\xf9i: h\u1ecfi h\xe3ng bay tr\u01b0\u1edbc khi mang, nhi\u1ec1u h\xe3ng kh\xf4ng cho \u0111\u1ec3 trong h\xe0nh l\xfd x\xe1ch tay. Tr\xean t\xe0u cao t\u1ed1c, c\u1ea3ng kh\xf4ng cho mang \u0111\u1ed3 \u0103n n\u1eb7ng m\xf9i, v\xe0 m\u1ed7i kh\xe1ch \u0111\u01b0\u1ee3c 20 kg h\xe0nh l\xfd.\n\nT\u1ecfi kh\xf4, h\xe0nh kh\xf4, h\u1ea3i s\u1ea3n kh\xf4: g\xf3i k\xedn nhi\u1ec1u l\u1edbp.","For fish sauce, wine and anything with a strong smell, ask the airline first. Many do not allow it in hand luggage. The ferry does not allow strong-smelling food, and each passenger may bring 20 kg.\n\nWrap dried garlic, shallots and seafood in several layers.")
B.aB8=new A.c("Bu\u1ed5i chi\u1ec1u t\u1ed1i c\xf3 th\u1ec3 c\xf3 mu\u1ed7i, nh\u1ea5t l\xe0 sau m\u01b0a. Mang kem ch\u1ed1ng mu\u1ed7i v\xe0 \xe1o d\xe0i tay, h\u1ecfi n\u01a1i \u1edf c\xf3 m\xe0n kh\xf4ng.\n\n\u0110i b\u1ee5i r\u1eadm, khe \u0111\xe1 th\xec mang gi\xe0y k\xedn, nh\xecn ch\u1ed7 \u0111\u1eb7t tay.","There can be mosquitoes at dusk, mostly after rain. Bring repellent and long sleeves, and ask if the room has a net.\n\nWear closed shoes near bushes and rocks, and look where you put your hands.")
B.aBb=new A.c("Ch\u01b0a c\xf3 ch\u1ee3 \u0111\xeam hay ph\u1ed1 \u0111i b\u1ed9 c\u1ed1 \u0111\u1ecbnh. \u0110\u1eb7c khu d\u1ef1 \u0111\u1ecbnh l\xe0m khu n\xe0y g\u1ea7n b\u1ebfn c\u1ea3ng, ph\u01b0\u01a1ng \xe1n t\xednh trong n\u0103m 2027.\n\nBu\u1ed5i t\u1ed1i b\u1ea1n c\xf3 th\u1ec3 \u0103n h\u1ea3i s\u1ea3n, d\u1ea1o b\u1edd k\xe8. Ban ng\xe0y c\xf3 ch\u1ee3 An V\u0129nh, g\u1ea7n b\u01b0u \u0111i\u1ec7n.","There is no regular night market or walking street yet. The authorities plan one near the port and expect to draw it up in 2027.\n\nIn the evening you can eat seafood and walk along the sea wall. By day there is the market in An V\u0129nh, near the post office.")
B.aBg=new A.c("N\xean mang theo:\n\n\u2022 Gi\u1ea5y t\u1edd: c\u0103n c\u01b0\u1edbc ho\u1eb7c h\u1ed9 chi\u1ebfu, c\u1ea7n khi mua v\xe9 t\xe0u\n\u2022 Ti\u1ec1n m\u1eb7t \u0111\u1ee7 cho c\u1ea3 chuy\u1ebfn\n\u2022 Kem ch\u1ed1ng n\u1eafng, m\u0169, \xe1o d\xe0i tay\n\u2022 Gi\xe0y ho\u1eb7c d\xe9p b\xe1m t\u1ed1t\n\u2022 Thu\u1ed1c c\xe1 nh\xe2n v\xe0 thu\u1ed1c ch\u1ed1ng say s\xf3ng\n\u2022 S\u1ea1c d\u1ef1 ph\xf2ng, t\xfai ch\u1ed1ng n\u01b0\u1edbc cho \u0111i\u1ec7n tho\u1ea1i","Bring:\n\n\u2022 Passport or ID card, needed to buy ferry tickets\n\u2022 Enough cash for the whole trip\n\u2022 Sunscreen, a hat and long sleeves\n\u2022 Shoes with a good grip\n\u2022 Your own medicine and something for seasickness\n\u2022 A power bank and a waterproof bag for your phone")
B.aBm=new A.c("Ch\u01b0a. T\u1ec9nh l\u1eadp C\xf4ng vi\xean \u0111\u1ecba ch\u1ea5t L\xfd S\u01a1n \u2013 Sa Hu\u1ef3nh n\u0103m 2015, r\u1ed3i d\u1eebng vi\u1ec7c \u0111\u1ec1 ngh\u1ecb UNESCO c\xf4ng nh\u1eadn. L\xfd S\u01a1n v\u1eabn c\xf3 nhi\u1ec1u di t\xedch qu\u1ed1c gia v\xe0 c\u1ea3nh n\xfai l\u1eeda r\u1ea5t \u0111\u1eb7c bi\u1ec7t.","No. The province set up the L\xfd S\u01a1n \u2013 Sa Hu\u1ef3nh Geopark in 2015, then stopped its request for UNESCO recognition. The island still has national heritage sites and striking volcanic scenery.")
B.aBr=new A.c("H\u1ecfi b\xe1c s\u0129 tr\u01b0\u1edbc chuy\u1ebfn \u0111i. Mang \u0111\u1ee7 thu\u1ed1c cho c\u1ea3 chuy\u1ebfn v\xe0 th\xeam v\xe0i ng\xe0y, ph\xf2ng khi t\xe0u ngh\u1ec9. \u0110\u1ec3 thu\u1ed1c trong t\xfai x\xe1ch tay, k\xe8m \u0111\u01a1n thu\u1ed1c.\n\nN\xf3i tr\u01b0\u1edbc v\u1edbi n\u01a1i \u1edf v\xe0 qu\xe1n v\u1ec1 m\xf3n ph\u1ea3i ki\xeang. Tr\xean \u0111\u1ea3o c\xf3 Trung t\xe2m Y t\u1ebf, g\u1ea7n c\u1ea3ng B\u1ebfn \u0110\xecnh.","Ask your doctor before the trip. Bring enough medicine for the whole trip and a few extra days in case the ferries stop, and keep it in your hand bag with the prescription.\n\nTell your stay and the restaurants what you cannot eat. The island has a Medical Center near B\u1ebfn \u0110\xecnh port.")
B.aBq=new A.c("M\xecnh ch\u01b0a c\xf3 tin v\u1ec1 d\u1ecbch b\u1ec7nh tr\xean \u0111\u1ea3o. Ch\u1ed1ng mu\u1ed7i b\u1eb1ng kem v\xe0 \xe1o d\xe0i tay, v\xe0 h\u1ecfi b\xe1c s\u0129 tr\u01b0\u1edbc chuy\u1ebfn \u0111i n\u1ebfu b\u1ea1n lo v\u1ec1 ti\xeam ph\xf2ng.","I do not have information about diseases on the island. Protect yourself from mosquitoes with repellent and long sleeves, and ask your doctor about vaccines before the trip.")
B.aBx=new A.c("Tr\xean \u0111\u1ea3o c\xf3 b\u1ed1n t\xf4n gi\xe1o: Ph\u1eadt gi\xe1o \u0111\xf4ng t\xedn \u0111\u1ed3 nh\u1ea5t, r\u1ed3i \u0111\u1ebfn Cao \u0110\xe0i, C\xf4ng gi\xe1o v\xe0 Tin L\xe0nh. Nhi\u1ec1u nh\xe0 c\xf2n th\u1edd t\u1ed5 ti\xean, c\xe1 \xd4ng v\xe0 c\xe1c v\u1ecb ti\u1ec1n hi\u1ec1n.\n\n\u0110\u1ea3o c\xf3 6 ng\xf4i ch\xf9a. Nh\xe0 th\u1edd C\xf4ng gi\xe1o duy nh\u1ea5t \u1edf th\xf4n \u0110\xf4ng An H\u1ea3i, xong n\u0103m 1966. App ch\u01b0a c\xf3 gi\u1edd l\u1ec5.","The island has four religions: Buddhism has the most followers, then Cao \u0110\xe0i, Catholicism and Protestantism. Many families also worship their ancestors, the whale god and the village founders.\n\nThere are 6 pagodas. The only Catholic church is in \u0110\xf4ng An H\u1ea3i hamlet, finished in 1966. The app does not have the times of mass.")
B.aBB=new A.c("Theo s\xe1ch \u0110\u1ecba ch\xed huy\u1ec7n L\xfd S\u01a1n, 2024, v\xe0 \u0111\u1ec1 \xe1n \u0111\xf4 th\u1ecb lo\u1ea1i III.","From the book \u0110\u1ecba ch\xed huy\u1ec7n L\xfd S\u01a1n, 2024, and the class III urban plan.")
B.aBH=new A.c("M\xecnh \u0111\u01b0\u1ee3c ng\u01b0\u1eddi l\xe0m app d\u1ea1y t\u1eebng b\xe0i, l\u1ea5y t\u1eeb s\xe1ch \u0110\u1ecba ch\xed huy\u1ec7n L\xfd S\u01a1n, trang c\u1ee7a \u0111\u1eb7c khu, trang c\u1ee7a c\u1ea3ng v\xe0 b\xe1o ch\xed.\n\nM\u1ed7i s\xe1ng m\xe1y ch\u1ee7 t\xecm tin m\u1edbi v\u1ec1 L\xfd S\u01a1n cho m\xecnh: ch\u1ec9 t\xean b\xe0i, ng\xe0y v\xe0 \u0111\u01b0\u1eddng d\u1eabn. L\u1ecbch t\xe0u th\xec c\u1eadp nh\u1eadt nhi\u1ec1u l\u1ea7n trong ng\xe0y.","The people who make the app teach me, using the book \u0110\u1ecba ch\xed huy\u1ec7n L\xfd S\u01a1n, the official L\xfd S\u01a1n and port websites, and newspapers.\n\nEvery morning a server looks for news about L\xfd S\u01a1n for me: only titles, dates and links. Ferry times update many times a day.")
B.aBL=new A.c("N\xean c\xf3, nh\u1ea5t l\xe0 khi \u0111i bi\u1ec3n, l\u1eb7n ho\u1eb7c \u0111i v\xe0o m\xf9a s\xf3ng. Xem h\u1ee3p \u0111\u1ed3ng c\xf3 tr\u1ea3 cho: tai n\u1ea1n, l\u1eb7n bi\u1ec3n, \u0111\u01b0a ng\u01b0\u1eddi b\u1ec7nh v\xe0o \u0111\u1ea5t li\u1ec1n, v\xe0 tr\u1ec5 chuy\u1ebfn v\xec th\u1eddi ti\u1ebft.\n\nApp kh\xf4ng b\xe1n b\u1ea3o hi\u1ec3m v\xe0 ch\u01b0a c\xf3 th\xf4ng tin v\u1ec1 b\u1ea3o hi\u1ec3m trong v\xe9 t\xe0u, b\u1ea1n h\u1ecfi c\u1ea3ng.","It is a good idea, mostly for sea trips, diving or the rough season. Check that it covers accidents, diving, transport to a hospital on the mainland and delays from weather.\n\nThe app does not sell insurance.")
B.aBN=new A.c("L\xfd S\u01a1n r\u1ed9ng kho\u1ea3ng 10,4 km\xb2, g\u1ed3m \u0110\u1ea3o L\u1edbn v\xe0 \u0110\u1ea3o B\xe9. Ri\xeang \u0110\u1ea3o B\xe9 kho\u1ea3ng 0,67 km\xb2.","L\xfd S\u01a1n covers about 10.4 km\xb2, the main island and \u0110\u1ea3o B\xe9 together. \u0110\u1ea3o B\xe9 alone is about 0.67 km\xb2.")
B.aBP=new A.c("C\xf3 b\u1ec7nh n\u1ec1n ho\u1eb7c \u0111ang mang thai th\xec h\u1ecfi b\xe1c s\u0129, d\u01b0\u1ee3c s\u0129 tr\u01b0\u1edbc khi u\u1ed1ng thu\u1ed1c.","If you have a health condition or are pregnant, ask a doctor or pharmacist before taking medicine.")
B.aBZ=new A.c("B\u1ea1n nh\u1edd ng\u01b0\u1eddi b\xe1n g\u1eedi, nhi\u1ec1u n\u01a1i nh\u1eadn chuy\u1ec3n h\xe0ng v\xe0o \u0111\u1ea5t li\u1ec1n, ho\u1eb7c t\u1ef1 g\u1eedi \u1edf b\u01b0u \u0111i\u1ec7n tr\xean \u0111\u01b0\u1eddng ch\xednh An V\u0129nh, g\u1ea7n ch\u1ee3.\n\nH\u1ecfi ph\xed v\xe0 s\u1ed1 ng\xe0y tr\u01b0\u1edbc khi g\u1eedi. Bi\u1ec3n \u0111\u1ed9ng th\xec h\xe0ng \u0111i ch\u1eadm.","Ask the seller to send it, as many ship to the mainland, or send it yourself at the post office on the main road in An V\u0129nh, near the market.\n\nAsk about the fee and the number of days. Parcels are slow when the sea is rough.")
B.aC1=new A.c("L\u1eb7n ng\u1eafm san h\xf4 b\u1eb1ng k\xednh v\xe0 \u1ed1ng th\u1edf th\xec kh\xf4ng c\u1ea7n ch\u1ee9ng ch\u1ec9. L\u1eb7n b\xecnh h\u01a1i m\xe0 ch\u01b0a c\xf3 ch\u1ee9ng ch\u1ec9 th\xec ph\u1ea3i c\xf3 hu\u1ea5n luy\u1ec7n vi\xean k\xe8m su\u1ed1t bu\u1ed5i.\n\nH\u1ecfi n\u01a1i t\u1ed5 ch\u1ee9c: ng\u01b0\u1eddi k\xe8m c\xf3 ch\u1ee9ng ch\u1ec9 kh\xf4ng, c\xf3 gi\u1ea5y ph\xe9p kh\xf4ng, c\xf3 b\u1ea3o hi\u1ec3m kh\xf4ng. B\u1ec7nh tim, huy\u1ebft \xe1p, vi\xeam tai th\xec h\u1ecfi b\xe1c s\u0129 tr\u01b0\u1edbc.","You do not need a certificate to snorkel. To scuba dive without one, an instructor must stay with you the whole time.\n\nAsk the operator about the instructor's certificate, the licence and insurance. If you have heart, blood pressure or ear problems, ask a doctor first.")
B.aC5=new A.c("Theo k\u1ebf ho\u1ea1ch c\u1ee7a UBND \u0111\u1eb7c khu, th\xe1ng 7/2026.","From a plan of the L\xfd S\u01a1n authorities, July 2026.")
B.aCa=new A.c("\u0110i trong 1 ng\xe0y \u0111\u01b0\u1ee3c, n\u1ebfu ra chuy\u1ebfn s\xe1ng s\u1edbm v\xe0 v\u1ec1 chuy\u1ebfn chi\u1ec1u. Th\u1eddi gian \u0111\xf3 \u0111\u1ee7 \u0111\u1ec3 \u0111i m\u1ed9t v\xf2ng \u0110\u1ea3o L\u1edbn. Mu\u1ed1n sang \u0110\u1ea3o B\xe9 th\xec n\xean \u1edf l\u1ea1i \xedt nh\u1ea5t m\u1ed9t \u0111\xeam.","You can do it in 1 day if you take an early ferry out and an afternoon ferry back. That is enough for a loop of the main island. For \u0110\u1ea3o B\xe9, stay at least one night.")
B.aCc=new A.c("Ng\u01b0\u1eddi Vi\u1ec7t ra khai ph\xe1 L\xfd S\u01a1n t\u1eeb \u0111\u1ea7u th\u1ebf k\u1ef7 17: c\xf2n gi\u1eef \u0111\u01b0\u1ee3c v\u0103n b\u1ea3n n\u0103m 1604 cho ng\u01b0\u1eddi h\u1ecd B\xf9i \u1edf x\xe3 T\u01b0 Cung ra \u0111\u1ea3o.\n\nD\xe2n \u0111\u1ea3o nh\u1edb \u01a1n 15 v\u1ecb ti\u1ec1n hi\u1ec1n, t\u1ee9c nh\u1eefng ng\u01b0\u1eddi \u0111i tr\u01b0\u1edbc:\n\n\u2022 8 v\u1ecb t\u1eeb l\xe0ng An H\u1ea3i, g\u1ecdi l\xe0 b\xe1t hi\u1ec1n\n\u2022 7 v\u1ecb t\u1eeb l\xe0ng An V\u0129nh, g\u1ecdi l\xe0 th\u1ea5t t\u1ed9c\n\nNg\xe0y nay \u0111\u1ea3o th\u1edd ti\u1ec1n hi\u1ec1n c\u1ee7a 13 d\xf2ng h\u1ecd.","Vietnamese settlers came in the early 17th century. A document from 1604 allowed people of the B\xf9i family to open up the island.\n\nIslanders honour 15 founders:\n\n\u2022 8 from An H\u1ea3i village\n\u2022 7 from An V\u0129nh village\n\nFounders of 13 families are worshipped today.")
B.aCp=new A.c("Ch\u1ed7 t\u1eafm \u0111\u01b0\u1ee3c nhi\u1ec1u ng\u01b0\u1eddi ch\u1ecdn l\xe0 B\xe3i Hang v\xe0 B\xe3i Sau tr\xean \u0110\u1ea3o B\xe9, v\xe0o ng\xe0y bi\u1ec3n \xeam.\n\n\u2022 Ch\u1ec9 t\u1eafm \u1edf b\xe3i c\xf3 ng\u01b0\u1eddi, h\u1ecfi ng\u01b0\u1eddi d\xe2n ch\u1ed7 n\xe0o t\u1eafm \u0111\u01b0\u1ee3c h\xf4m \u0111\xf3\n\u2022 Tr\xe1nh \u0111\xe1 ng\u1ea7m v\xe0 d\xf2ng ch\u1ea3y xi\u1ebft\n\u2022 Mang gi\xe0y \u0111i bi\u1ec3n, \u0111\xe1 \u1edf \u0111\xe2y s\u1eafc","Most people swim at B\xe3i Hang and B\xe3i Sau beaches on \u0110\u1ea3o B\xe9, on calm days.\n\n\u2022 Only swim where other people are, and ask local people where it is safe that day\n\u2022 Keep away from rocks under the water and strong currents\n\u2022 Wear water shoes, the rocks are sharp")
B.aCs=new A.c("C\xf3 n\u01a1i ch\u1ec9 nh\u1eadn ti\u1ec1n m\u1eb7t, n\xean b\u1ea1n h\u1ecfi tr\u01b0\u1edbc khi d\xf9ng d\u1ecbch v\u1ee5. N\xean mang \u0111\u1ee7 ti\u1ec1n m\u1eb7t cho c\u1ea3 chuy\u1ebfn, nh\u1ea5t l\xe0 khi sang \u0110\u1ea3o B\xe9.\n\nAgribank c\xf3 chi nh\xe1nh v\xe0 c\xe2y ATM tr\xean \u0110\u1ea3o L\u1edbn, nh\u01b0ng m\xe1y c\xf3 l\xfac h\u1ebft ti\u1ec1n.","Some places only take cash, so ask before you order. Bring enough cash for the whole trip, especially if you go to \u0110\u1ea3o B\xe9.\n\nAgribank has a branch and an ATM on the main island, but it sometimes runs out of money.")
B.aCw=new A.c("T\u1ecfi c\xf4 \u0111\u01a1n, c\xf2n g\u1ecdi l\xe0 t\u1ecfi m\u1ed9t, l\xe0 c\u1ee7 t\u1ecfi ch\u1ec9 c\xf3 m\u1ed9t t\xe9p. Lo\u1ea1i n\xe0y \xedt n\xean th\u01b0\u1eddng \u0111\u1eaft h\u01a1n t\u1ecfi nhi\u1ec1u t\xe9p.","Lonely garlic is a bulb with only one clove. It is rare, so it usually costs more than normal garlic.")
B.aCO=new A.c("Mang c\u0103n c\u01b0\u1edbc ho\u1eb7c h\u1ed9 chi\u1ebfu, c\u1ea7n khi mua v\xe9 v\xe0 khi l\xean t\xe0u. N\xean ch\u1ee5p \u1ea3nh gi\u1ea5y t\u1edd l\u01b0u trong \u0111i\u1ec7n tho\u1ea1i ph\xf2ng khi m\u1ea5t.","Bring your ID card or passport. You need it to buy a ticket and to board. Keep a photo of it on your phone in case you lose it.")
B.aD8=new A.c("C\u1ea3ng v\u1ee5 v\xe0 c\u1ea3ng Sa K\u1ef3 quy\u1ebft \u0111\u1ecbnh, kh\xf4ng c\xf3 m\u1ed9t con s\u1ed1 c\u1ed1 \u0111\u1ecbnh cho kh\xe1ch.\n\nTheo d\xf5i c\u1ee7a app trong th\xe1ng 12/2026: nh\u1eefng ng\xe0y c\u1ea3ng cho t\xe0u ngh\u1ec9, s\xf3ng d\u1ef1 b\xe1o \u0111\u1ec1u t\u1eeb 2,3 m tr\u1edf l\xean. Nh\u1eefng ng\xe0y t\xe0u ch\u1ea1y, s\xf3ng t\u1eeb 2 m tr\u1edf xu\u1ed1ng.","The port authorities decide, and there is no single number published for passengers.\n\nWhat the app saw in December 2026: on days without ferries the forecast waves were 2.3 m or more, and on days with ferries they were 2 m or less.")
B.aDc=new A.c("B\u1ea1n h\u1ecfi ph\xf2ng v\xe9 v\u1ec1 gi\xe1 cho ng\u01b0\u1eddi l\u1edbn tu\u1ed5i, tr\u1ebb em, h\u1ecdc sinh ho\u1eb7c \u0111o\xe0n \u0111\xf4ng: 0255 3626 431.","Ask the ticket office about fares for older people, children, students or groups: 0255 3626 431.")
B.aDg=new A.c("C\xf3 ng\u01b0 d\xe2n nh\u1eadn kh\xe1ch theo nh\xf3m nh\u1ecf: b\u1eaft cua \u0111\xeam, c\xe2u \u0111\xeam, \u0111\xe1nh l\u01b0\u1edbi, g\u1ee1 c\xe1. Th\u01b0\u1eddng m\u1ed7i nh\xf3m 3\u20135 ho\u1eb7c 7\u201310 ng\u01b0\u1eddi.\n\nApp ch\u01b0a c\xf3 s\u1ed1 li\xean h\u1ec7 ri\xeang cho lo\u1ea1i tour n\xe0y. B\u1ea1n h\u1ecfi n\u01a1i \u1edf, ho\u1eb7c xem c\xe1c tour \u0111ang c\xf3 trong app. Ch\u1ec9 \u0111i khi bi\u1ec3n \xeam v\xe0 c\xf3 \xe1o phao.","Some fishermen take small groups for night crab hunting, night fishing and net fishing, usually 3 to 5 or 7 to 10 people.\n\nThe app has no contact for these trips yet. Ask the place where you stay, or see the tours in the app. Only go on a calm sea, with a life jacket.")
B.aDk=new A.c("N\xfai l\u1eeda t\u1ea1o n\xean \u0111\u1ea3o kho\u1ea3ng 1 tri\u1ec7u n\u0103m tr\u01b0\u1edbc. Kho\u1ea3ng 2.500 n\u0103m tr\u01b0\u1edbc \u0111\xe3 c\xf3 ng\u01b0\u1eddi Sa Hu\u1ef3nh s\u1ed1ng \u1edf X\xf3m \u1ed0c v\xe0 Su\u1ed1i Ch\xecnh, sau \u0111\xf3 l\xe0 ng\u01b0\u1eddi Ch\u0103m. Ng\u01b0\u1eddi Vi\u1ec7t ra khai ph\xe1 t\u1eeb \u0111\u1ea7u th\u1ebf k\u1ef7 17.","Volcanoes built the island about a million years ago. People of the Sa Hu\u1ef3nh culture lived at X\xf3m \u1ed0c and Su\u1ed1i Ch\xecnh about 2,500 years ago, and the Cham came after them. Vietnamese settlers arrived in the early 17th century.")
B.aDm=new A.c("V\xe0o \u0111\xecnh, ch\xf9a, l\u0103ng: m\u1eb7c k\xedn \u0111\xe1o, che vai v\xe0 g\u1ed1i, gi\u1eef y\xean l\u1eb7ng.\n\n\u0110i ch\u01a1i ngo\xe0i tr\u1eddi: \xe1o d\xe0i tay ch\u1ed1ng n\u1eafng, m\u0169, gi\xe0y ho\u1eb7c d\xe9p b\xe1m t\u1ed1t. Bu\u1ed5i t\u1ed1i g\u1ea7n bi\u1ec3n c\xf3 gi\xf3, n\xean mang \xe1o kho\xe1c m\u1ecfng.","In temples and pagodas, dress modestly, cover your shoulders and knees, and keep quiet.\n\nOutdoors, wear long sleeves for the sun, a hat and shoes with a good grip. It is windy by the sea in the evening, so bring a light jacket.")
B.aDt=new A.c("Chuy\u1ebfn \u0111i kho\u1ea3ng 35 ph\xfat, n\xean \u0111i v\u1ec7 sinh \u1edf c\u1ea3ng tr\u01b0\u1edbc khi l\xean t\xe0u v\xe0 mang theo n\u01b0\u1edbc. Mu\u1ed1n ch\u1eafc th\xec h\u1ecfi c\u1ea3ng.","The trip takes about 35 minutes, so use the toilet at the port first and bring water. Ask the port to be sure.")
B.aDD=new A.c(y.O,"Yes. To ride a motorbike you need a licence that is valid in Vietnam for that kind of bike, and a helmet. Do not ride after drinking.\n\nWithout a licence, take the electric cart with a driver or a motorbike taxi from the port gate.")
B.aDE=new A.c("Tr\u1ebb em ch\u01b0a c\xf3 c\u0103n c\u01b0\u1edbc th\xec h\u1ecfi c\u1ea3ng c\u1ea7n gi\u1ea5y t\u1edd g\xec: 0255 3626 431.","Ask the port which papers children need: 0255 3626 431.")
B.aDN=new A.c("N\xean th\u1eed c\xe1c m\xf3n n\xe0y, theo gi\u1edbi thi\u1ec7u c\u1ee7a qu\xe1n trong app:\n\n\u2022 G\u1ecfi t\u1ecfi: qu\xe1n Xu\xe2n Truy\u1ec1n, nh\xe0 h\xe0ng Long Hi\u1ec1n\n\u2022 Ch\xe1o nhum, s\xf2 \u0111i\u1ec7p n\u01b0\u1edbng m\u1ee1 h\xe0nh: nh\xe0 h\xe0ng Long Hi\u1ec1n\n\u2022 G\u1ecfi rong bi\u1ec3n, ch\u1ea3 cu\u1ed1n rau c\xe2u: qu\xe1n Xu\xe2n Truy\u1ec1n\n\u2022 \u1ed0c h\u01b0\u01a1ng n\u01b0\u1edbng: qu\xe1n \u1ed1c Ch\u1ecb T\u01b0\n\u2022 B\xe1nh \xedt l\xe1 gai: h\u1ecfi mua \u1edf ch\u1ee3","Try these, from the restaurants in the app:\n\n\u2022 Garlic shoot salad: Xu\xe2n Truy\u1ec1n, Long Hi\u1ec1n\n\u2022 Sea urchin porridge, grilled scallops: Long Hi\u1ec1n\n\u2022 Seaweed salad, agar rolls: Xu\xe2n Truy\u1ec1n\n\u2022 Grilled sea snails: Ch\u1ecb T\u01b0\n\u2022 Ramie leaf cakes: ask at the market")
B.aDU=new A.c("mang xe l\xean t\xe0u","taking a motorbike or car on the ferry")
B.aDZ=new A.c("n\u01a1i b\xe1n SIM","where to buy a SIM card")
B.aE_=new A.c("quy \u0111\u1ecbnh bay flycam","the rules for flying a drone")
B.aE2=new A.Sm(B.qp,2)
B.aE9=new A.c("B\u1ea1n h\u1ecfi n\u01a1i \u0111ang \u1edf ho\u1eb7c C\xf4ng an L\xfd S\u01a1n 0255 3867 231 tr\u01b0\u1edbc, v\xec ven bi\u1ec3n c\xf3 gi\xf3 m\u1ea1nh v\xe0 c\xf3 ch\u1ed7 kh\xf4ng cho \u1edf l\u1ea1i \u0111\xeam.","Ask the place where you are staying or L\xfd S\u01a1n police at 0255 3867 231 first. The coast is windy and some places do not allow overnight stays.")
B.aEa=new A.c("\u0110\u1ec3 kh\u1ecfi b\u1ea5t ng\u1edd khi t\xednh ti\u1ec1n:\n\n\u2022 Xem b\u1ea3ng gi\xe1 tr\u01b0\u1edbc, h\u1ecfi gi\xe1 theo kg v\u1edbi h\u1ea3i s\u1ea3n\n\u2022 C\xe2n tr\u01b0\u1edbc m\u1eb7t, ch\u1ed1t gi\xe1 r\u1ed3i m\u1edbi cho n\u1ea5u\n\u2022 H\u1ecfi c\xf3 t\xednh th\xeam ti\u1ec1n ch\u1ebf bi\u1ebfn, kh\u0103n, n\u01b0\u1edbc kh\xf4ng\n\u2022 Gi\u1eef h\xf3a \u0111\u01a1n\n\nN\xf3i chuy\u1ec7n kh\xf4ng xong th\xec g\u1ecdi 1800 6838, t\u1ed5ng \u0111\xe0i h\u1ed7 tr\u1ee3 ng\u01b0\u1eddi ti\xeau d\xf9ng, ho\u1eb7c C\xf4ng an L\xfd S\u01a1n.","To avoid surprises on the bill:\n\n\u2022 Look at the price list, and ask the price per kilo for seafood\n\u2022 Have it weighed in front of you and agree on the price before cooking\n\u2022 Ask about extra charges for cooking, towels and drinks\n\u2022 Keep the receipt\n\nIf you cannot settle it, call 1800 6838, the consumer hotline, or L\xfd S\u01a1n police.")
B.aEh=new A.c("l\u1ecbch c\xfap n\u01b0\u1edbc","water cuts")
B.aEm=new A.c("B\xe0 con tr\u1ea3i \u0111\u1ea5t bazan, r\u1ed3i ph\u1ee7 m\u1ed9t l\u1edbp c\xe1t tr\u1eafng l\xean tr\xean, v\xe0 c\u1eafm t\u1eebng t\xe9p t\u1ecfi xu\u1ed1ng. C\xe1t gi\u1eef \u1ea9m v\xe0 cho c\u1ee7 tr\u1eafng, th\u01a1m. Ru\u1ed9ng c\xf3 b\u1edd \u0111\xe1 ch\u1eafn gi\xf3 bi\u1ec3n.\n\nT\u1ecfi xu\u1ed1ng gi\u1ed1ng kho\u1ea3ng th\xe1ng 9 \xe2m l\u1ecbch, thu ho\u1ea1ch kho\u1ea3ng th\xe1ng Gi\xeang.","Farmers spread basalt soil, cover it with white sand and push in each clove by hand. The sand keeps the moisture and gives white, fragrant bulbs. Stone walls keep off the sea wind.\n\nPlanting is around the 9th lunar month and harvest around the 1st.")
B.aEn=new A.c('B\u1ea1n m\u1edf tab C\xe1 nh\xe2n, b\u1ea5m "D\xe0nh cho c\u01a1 s\u1edf d\u1ecbch v\u1ee5", \u0111\u0103ng nh\u1eadp r\u1ed3i g\u1eedi y\xeau c\u1ea7u. Ng\u01b0\u1eddi qu\u1ea3n tr\u1ecb duy\u1ec7t xong th\xec b\u1ea1n t\u1ef1 s\u1eeda \u0111\u01b0\u1ee3c gi\xe1, gi\u1edd m\u1edf c\u1eeda v\xe0 t\xecnh tr\u1ea1ng c\xf2n ph\xf2ng.','Open the Profile tab, tap "For local businesses", sign in and send a request. Once it is approved, you can update your own prices, hours and availability.')
B.aEt=new A.c("App ch\u01b0a c\xf3 \u0111\u1ecba ch\u1ec9 si\xeau th\u1ecb hay t\u1ea1p h\xf3a n\xe0o \u0111\xe3 x\xe1c minh. B\u1ea1n t\u1edbi khu ch\u1ee3 An V\u0129nh, g\u1ea7n b\u01b0u \u0111i\u1ec7n, quanh \u0111\xf3 c\xf3 nhi\u1ec1u ti\u1ec7m nh\u1ecf b\xe1n \u0111\u1ed3 d\xf9ng h\u1eb1ng ng\xe0y.\n\n\u0110\u1ed3 ri\xeang nh\u01b0 kem ch\u1ed1ng n\u1eafng, \xe1o m\u01b0a, s\u1eefa, t\xe3 cho b\xe9 n\xean mang s\u1eb5n, tr\xean \u0111\u1ea3o \xedt l\u1ef1a ch\u1ecdn.","The app has no verified supermarket or shop yet. Go to the market area in An V\u0129nh, near the post office, where small shops sell daily goods.\n\nBring special items such as sunscreen, a raincoat, baby milk or diapers, as the choice here is small.")
B.aEB=new A.c("Nh\xe0 d\xe2n c\xf3 nu\xf4i ch\xf3, m\xecnh ch\u01b0a c\xf3 tin b\xe1o ch\xf3 d\u1eef. G\u1eb7p ch\xf3 l\u1ea1 th\xec \u0111i ch\u1eadm, \u0111\u1eebng ch\u1ea1y, \u0111\u1eebng tr\xeau.\n\nB\u1ecb c\u1eafn: r\u1eeda v\u1ebft c\u1eafn b\u1eb1ng x\xe0 ph\xf2ng d\u01b0\u1edbi v\xf2i n\u01b0\u1edbc 15 ph\xfat, r\u1ed3i t\u1edbi Trung t\xe2m Y t\u1ebf ngay \u0111\u1ec3 \u0111\u01b0\u1ee3c t\u01b0 v\u1ea5n ti\xeam d\u1ea1i, d\xf9 v\u1ebft nh\u1ecf.","Families keep dogs, and I have no reports of dangerous ones. Walk slowly past a strange dog, do not run or tease it.\n\nIf you are bitten, wash the wound with soap under running water for 15 minutes and go to the Medical Center at once to ask about a rabies shot, even for a small bite.")
B.aEC=new A.c("L\xfd S\u01a1n c\xf3 ch\xe8o SUP v\xe0 kayak, ch\u1ee7 y\u1ebfu quanh Hang C\xe2u v\xe0 v\xf9ng bi\u1ec3n \xeam. C\xe1c n\u01a1i cho thu\xea c\xf2n nh\u1ecf l\u1ebb, app ch\u01b0a c\xf3 s\u1ed1 c\u1ee7a n\u01a1i n\xe0o.\n\nB\u1ea1n nh\u1edd n\u01a1i \u1edf gi\u1edbi thi\u1ec7u, v\xe0 ch\u1ec9 ch\xe8o khi:\n\n\u2022 Bi\u1ec3n \xeam, c\xf3 ng\u01b0\u1eddi h\u01b0\u1edbng d\u1eabn\n\u2022 \u0110\u01b0\u1ee3c m\u1eb7c \xe1o phao \u0111\xfang c\u1ee1\n\u2022 N\u01a1i cho thu\xea c\xf3 gi\u1ea5y ph\xe9p","You can paddle a SUP or kayak on L\xfd S\u01a1n, mostly around Hang C\xe2u in calm water. The operators are small and the app has no number yet.\n\nAsk the place where you stay, and only go when:\n\n\u2022 The sea is calm and a guide is with you\n\u2022 You have a life jacket that fits\n\u2022 The operator has a licence")
B.aEF=new A.c("App ch\u1ec9 c\xf3 \u0111\u01b0\u1eddng ra \u0111\u1ea3o b\u1eb1ng t\xe0u cao t\u1ed1c t\u1eeb c\u1ea3ng Sa K\u1ef3. M\xecnh ch\u01b0a c\xf3 th\xf4ng tin v\u1ec1 chuy\u1ebfn bay n\xe0o ra L\xfd S\u01a1n.","The app only knows the speedboat from Sa K\u1ef3 port. I do not have information about any flight to L\xfd S\u01a1n.")
B.aEG=new A.c("L\xfd S\u01a1n c\xf3 hai \u0111\u1ea3o c\xf3 ng\u01b0\u1eddi \u1edf l\xe0 \u0110\u1ea3o L\u1edbn v\xe0 \u0110\u1ea3o B\xe9. \u0110\u1ea3o B\xe9 n\u1eb1m ph\xeda t\xe2y b\u1eafc, c\xe1ch kho\u1ea3ng 5 km. S\xe1t \u0110\u1ea3o L\u1edbn c\xf2n c\xf3 H\xf2n M\xf9 Cu, ch\u1ec9 l\xe0 m\u1ed9t m\u1ecfm \u0111\xe1 nh\u1ecf.","L\xfd S\u01a1n has two islands where people live: the main island and \u0110\u1ea3o B\xe9, about 5 km to the north-west. Close to the main island there is also H\xf2n M\xf9 Cu, a small rocky islet.")
B.aEI=new A.c("Kh\xf4ng thu\xea t\xe0u c\xe1 ho\u1eb7c ca n\xf4 nh\u1ecf \u0111\u1ec3 v\u01b0\u1ee3t bi\u1ec3n, r\u1ea5t nguy hi\u1ec3m. Ch\u1ec9 \u0111i t\xe0u kh\xe1ch \u1edf c\u1ea3ng Sa K\u1ef3 v\xe0 c\u1ea3ng B\u1ebfn \u0110\xecnh. T\xe0u kh\xe1ch ng\u1eebng th\xec \u0111\xf3 l\xe0 l\xfac bi\u1ec3n \u0111ang \u0111\u1ed9ng.","Do not hire a fishing boat or a small speedboat to cross the sea, it is very dangerous. Only take the passenger ferries at Sa K\u1ef3 and B\u1ebfn \u0110\xecnh ports. When they stop, the sea is rough.")
B.aEO=new A.c("Bi\u1ec3n \u0111\u1ed9ng c\xf3 th\u1ec3 k\u1eb9t l\u1ea1i \u0111\u1ea3o. C\u1ea7n ki\u1ec3m tra l\u1ea1i v\u1edbi c\u1ea3ng Sa K\u1ef3 tr\u01b0\u1edbc khi \u0111i.","Rough sea can leave you stuck on the island. Please check with Sa K\u1ef3 port before you travel.")
B.aES=new A.c("N\xean mua SIM \u1edf \u0111\u1ea5t li\u1ec1n tr\u01b0\u1edbc khi ra \u0111\u1ea3o. Tr\xean \u0111\u1ea3o th\xec h\u1ecfi b\u01b0u \u0111i\u1ec7n \u1edf An V\u0129nh.","Buy one on the mainland before you come. On the island, ask at the post office in An V\u0129nh.")
B.aEV=new A.c("L\xfd S\u01a1n ch\u01b0a ph\u1ea3i th\xe0nh ph\u1ed1. Th\xe1ng 12/2026, \u0111\u1eb7c khu \u0111\u01b0\u1ee3c c\xf4ng nh\u1eadn \u0111\u1ea1t \u0111\xf4 th\u1ecb lo\u1ea1i III, t\u1ee9c l\xe0 m\u1ed9t m\u1ee9c x\u1ebfp h\u1ea1ng v\u1ec1 d\xe2n s\u1ed1, \u0111\u01b0\u1eddng s\xe1, \u0111i\u1ec7n n\u01b0\u1edbc. T\xean g\u1ecdi v\u1eabn l\xe0 \u0111\u1eb7c khu L\xfd S\u01a1n.","L\xfd S\u01a1n is not a city. In December 2026 it was recognised as a class III urban area, which is a rating of population and services. Its name is still L\xfd S\u01a1n special zone.")
B.aEW=new A.c("Ng\u01b0\u1eddi \u0111\u1ea3o n\xf3i ti\u1ebfng Vi\u1ec7t, gi\u1ecdng mi\u1ec1n Trung. Nghe ch\u01b0a k\u1ecbp th\xec nh\u1edd b\xe0 con n\xf3i ch\u1eadm l\u1ea1i.\n\nKh\xe1ch n\u01b0\u1edbc ngo\xe0i: \xedt n\u01a1i n\xf3i ti\u1ebfng Anh, n\xean l\u01b0u s\u1eb5n t\xean v\xe0 \u0111\u1ecba ch\u1ec9 b\u1eb1ng ti\u1ebfng Vi\u1ec7t. App c\xf3 ti\u1ebfng Anh v\xe0 d\xf9ng \u0111\u01b0\u1ee3c khi m\u1ea5t m\u1ea1ng.","People speak Vietnamese with a central accent. Not many people speak English, so keep names and addresses in Vietnamese on your phone.\n\nA translation app helps. This app has English and Vietnamese, and place names stay in Vietnamese so that you can show them.")
B.v2=new A.c("Gi\xe1 v\xe0 gi\u1edd theo VnExpress, th\xe1ng 7/2026. N\xean h\u1ecfi l\u1ea1i tr\u01b0\u1edbc khi \u0111i.","Prices and times from VnExpress, July 2026. Please check again before you go.")
B.aFf=new A.c("Theo B\xe1o Vi\u1ec7t Nam News v\xe0 VietnamPlus.","Reported by Vi\u1ec7t Nam News and VietnamPlus.")
B.aFj=new A.c("App ch\u01b0a c\xf3 kh\xf3a ri\xeang. B\u1ea1n \u0111\u1eb7t m\u1eadt kh\u1ea9u ho\u1eb7c v\xe2n tay cho \u0111i\u1ec7n tho\u1ea1i, v\xe0 \u0111\u0103ng xu\u1ea5t \u1edf tab C\xe1 nh\xe2n khi d\xf9ng m\xe1y c\u1ee7a ng\u01b0\u1eddi kh\xe1c.","The app has no lock of its own. Set a passcode on your phone, and sign out on the Profile tab when you use somebody else's phone.")
B.aFu=new A.c("th\u1ef1c \u0111\u01a1n ti\u1ebfng Anh c\u1ee7a t\u1eebng qu\xe1n","which restaurants have an English menu")
B.aFw=new A.c("ti\u1ec7m gi\u1eb7t \u1ee7i","laundry services")
B.aFy=new A.c("\u0110i m\u1ed9t m\xecnh \u0111\u01b0\u1ee3c, ch\u1ec9 c\u1ea7n th\xeam v\xe0i th\xf3i quen:\n\n\u2022 B\xe1o n\u01a1i \u1edf bi\u1ebft b\u1ea1n \u0111\u1ecbnh \u0111i \u0111\xe2u, m\u1ea5y gi\u1edd v\u1ec1\n\u2022 Kh\xf4ng t\u1eafm bi\u1ec3n, kh\xf4ng leo n\xfai m\u1ed9t m\xecnh\n\u2022 Ch\u1ea1y xe ch\u1eadm, v\u1ec1 tr\u01b0\u1edbc khi tr\u1eddi t\u1ed1i\n\u2022 L\u01b0u s\u1ed1 n\u01a1i \u1edf v\xe0 s\u1ed1 kh\u1ea9n c\u1ea5p trong \u0111i\u1ec7n tho\u1ea1i","You can travel alone. A few habits help:\n\n\u2022 Tell the place where you stay where you are going and when you will be back\n\u2022 Do not swim or climb alone\n\u2022 Ride slowly and be back before dark\n\u2022 Keep the number of your stay and the emergency numbers in your phone")
B.aFz=new A.c("L\xfd S\u01a1n c\xf3 36 s\u1ea3n ph\u1ea9m OCOP: 1 s\u1ea3n ph\u1ea9m 5 sao, 5 s\u1ea3n ph\u1ea9m 4 sao v\xe0 30 s\u1ea3n ph\u1ea9m 3 sao. OCOP l\xe0 ch\u01b0\u01a1ng tr\xecnh x\u1ebfp sao cho \u0111\u1eb7c s\u1ea3n \u0111\u1ecba ph\u01b0\u01a1ng, s\u1ed1 sao in tr\xean bao b\xec.","L\xfd S\u01a1n has 36 OCOP products: one with 5 stars, five with 4 stars and thirty with 3 stars. OCOP rates local products, and the stars are printed on the pack.")
B.aFB=new A.c("C\xf3. N\u0103m 2020, \u0111\u1ea3o c\xf3 1 tr\u01b0\u1eddng trung h\u1ecdc ph\u1ed5 th\xf4ng, 2 tr\u01b0\u1eddng trung h\u1ecdc c\u01a1 s\u1edf, 3 tr\u01b0\u1eddng ti\u1ec3u h\u1ecdc v\xe0 3 tr\u01b0\u1eddng m\u1ea7m non.","Yes. In 2020 the island had one high school, two lower secondary schools, three primary schools and three kindergartens.")
B.aFF=new A.c("M\xecnh kh\xf4ng l\u01b0u v\xe0 kh\xf4ng g\u1eedi c\xe2u h\u1ecfi c\u1ee7a b\u1ea1n \u0111i \u0111\xe2u.","I do not save your questions or send them anywhere.")
B.aFH=new A.c("\u0110\u1ea3o do \u1ee6y ban nh\xe2n d\xe2n \u0111\u1eb7c khu L\xfd S\u01a1n qu\u1ea3n l\xfd, thu\u1ed9c t\u1ec9nh Qu\u1ea3ng Ng\xe3i. T\xean ng\u01b0\u1eddi \u0111\u1ee9ng \u0111\u1ea7u c\xf3 th\u1ec3 thay \u0111\u1ed5i, b\u1ea1n xem tr\xean trang c\u1ee7a \u0111\u1eb7c khu.","The People's Committee of L\xfd S\u01a1n special zone runs the island, under Qu\u1ea3ng Ng\xe3i province. The names of its leaders can change, so see the official website.")
B.aFL=new A.c("N\u1eafng g\u1eaft th\xec chia ng\xe0y l\xe0m hai:\n\n\u2022 S\xe1ng s\u1edbm v\xe0 sau 15 gi\u1edd 30: \u0111i Th\u1edbi L\u1edbi, Hang C\xe2u, C\u1ed5ng T\xf2 V\xf2\n\u2022 Tr\u01b0a: v\xe0o Ch\xf9a Hang n\u1eb1m trong hang \u0111\xe1, Nh\xe0 tr\u01b0ng b\xe0y Ho\xe0ng Sa, ho\u1eb7c ng\u1ed3i qu\xe1n n\u01b0\u1edbc\n\nMang n\u01b0\u1edbc, m\u0169 v\xe0 \xe1o d\xe0i tay.","On a hot day, split your plan:\n\n\u2022 Early morning and after 3:30 pm: Th\u1edbi L\u1edbi, Hang C\xe2u, T\xf2 V\xf2 Gate\n\u2022 Midday: Ch\xf9a Hang inside its cave, the Ho\xe0ng Sa museum, or a drinks shop\n\nBring water, a hat and long sleeves.")
B.aFN=new A.c("N\xean mang m\u1ed9t \xe1o kho\xe1c m\u1ecfng ch\u1eafn gi\xf3. \u0110\u1ea3o kh\xf4ng r\xe9t s\xe2u, nh\u01b0ng t\u1eeb th\xe1ng 12 \u0111\u1ebfn th\xe1ng 2 c\xf3 gi\xf3 m\u1ea1nh, ng\u1ed3i t\xe0u v\xe0 ch\u1ea1y xe bu\u1ed5i t\u1ed1i s\u1ebd l\u1ea1nh.\n\nM\xf9a h\xe8 ch\u1ec9 c\u1ea7n \xe1o d\xe0i tay ch\u1ed1ng n\u1eafng.","Bring a light windproof jacket. It never gets very cold, but from December to February the wind is strong, and the ferry and evening rides feel chilly.\n\nIn summer a long-sleeved sun shirt is enough.")
B.aG_=new A.c("C\u1ea7u T\xecnh Y\xeau \u1edf \u0110\u1ea3o B\xe9 l\xe0 ch\u1ed7 nhi\u1ec1u ng\u01b0\u1eddi ch\u1ee5p \u1ea3nh, c\xf3 thu kho\u1ea3ng 5.000\u0111 m\u1ed9t ng\u01b0\u1eddi.","The Love Bridge on \u0110\u1ea3o B\xe9 is a popular photo spot. It costs about 5,000 VND per person.")
B.f0=new A.c("Theo s\xe1ch \u0110\u1ecba ch\xed huy\u1ec7n L\xfd S\u01a1n, 2024.","From the book \u0110\u1ecba ch\xed huy\u1ec7n L\xfd S\u01a1n, 2024.")
B.aGb=new A.c("Ng\u01b0\u1eddi l\u1edbn tu\u1ed5i \u0111i \u0111\u01b0\u1ee3c, n\xean ch\u1ecdn n\u01a1i \xedt b\u1eadc v\xe0 \xedt d\u1ed1c:\n\n\u2022 \u0110i quanh \u0111\u1ea3o b\u1eb1ng xe \u0111i\u1ec7n c\xf3 t\xe0i x\u1ebf\n\u2022 Ng\u1eafm ru\u1ed9ng t\u1ecfi, Nh\xe0 tr\u01b0ng b\xe0y H\u1ea3i \u0111\u1ed9i Ho\xe0ng Sa, \u0111\xecnh An V\u0129nh\n\u2022 Ng\u1eafm C\u1ed5ng T\xf2 V\xf2 t\u1eeb tr\xean b\u1edd, kh\xf4ng xu\u1ed1ng gh\u1ec1nh \u0111\xe1\n\nNg\u1ed3i gi\u1eefa t\xe0u cho \u0111\u1ee1 l\u1eafc.","Older visitors can enjoy the island. Choose places with few steps:\n\n\u2022 Go around the island by electric cart with a driver\n\u2022 See the garlic fields, the Ho\xe0ng Sa Fleet Museum and An V\u0129nh Communal House\n\u2022 Look at T\xf2 V\xf2 Gate from the shore, not from the rocks\n\nSit in the middle of the ferry, where it moves least.")
B.aGg=new A.c("App ch\u1ec9 d\xf9ng v\u1ecb tr\xed khi b\u1ea1n cho ph\xe9p, \u0111\u1ec3 ch\u1ec9 \u0111\u01b0\u1eddng, t\xednh kho\u1ea3ng c\xe1ch, \u0111\xf3ng d\u1ea5u v\xe0 b\xe1o khi g\u1ea7n \u0111i\u1ec3m tham quan. V\u1ecb tr\xed kh\xf4ng l\u01b0u l\u1ea1i v\xe0 kh\xf4ng g\u1eedi \u0111i.\n\nC\xe2u b\u1ea1n h\u1ecfi m\xecnh c\u0169ng ch\u1ec9 n\u1eb1m tr\xean m\xe1y n\xe0y, \u0111\xf3ng app l\xe0 m\u1ea5t.","The app uses your location only if you allow it: for directions, distances, stamps and the note when a sight is near. It is not stored or sent.\n\nWhat you ask me also stays on this phone and is gone when you close the app.")
B.aGj=new A.c("Ch\xf9a Hang ph\u1ea3i b\u01b0\u1edbc xu\u1ed1ng nhi\u1ec1u b\u1eadc \u0111\xe1. \u0110\u01b0\u1eddng l\xean Th\u1edbi L\u1edbi d\u1ed1c.","Ch\xf9a Hang has many stone steps going down. The road up Th\u1edbi L\u1edbi is steep.")
B.aGq=new A.c("\u0110\xe2y l\xe0 c\xe1c m\xf3n b\xe1o gi\u1edbi thi\u1ec7u khi t\u1edbi L\xfd S\u01a1n: \u1ed1c c\u1eeb, \u1ed1c t\u01b0\u1ee3ng, c\xe1 t\xe0 ma, ch\u1ea3 c\xe1, g\u1ecfi t\u1ecfi, cua hu\u1ef3nh \u0111\u1ebf, b\xe1nh \xedt l\xe1 gai v\xe0 d\u01b0a h\u1ea5u h\u1eafc m\u1ef9 nh\xe2n.\n\nM\xf3n c\xf3 theo m\xf9a v\xe0 theo ng\xe0y. App ch\u01b0a bi\u1ebft qu\xe1n n\xe0o \u0111ang b\xe1n, b\u1ea1n g\u1ecdi h\u1ecfi qu\xe1n tr\u01b0\u1edbc.","Newspapers suggest these on L\xfd S\u01a1n: sea snails, t\xe0 ma fish, fish cakes, garlic salad, hu\u1ef3nh \u0111\u1ebf crab, ramie leaf cakes and local black watermelon.\n\nThey depend on the season and the day. The app does not know who has them now, so call a restaurant first.")
B.aGr=new A.c("L\xean t\xe0u, ca n\xf4 th\xec m\u1eb7c \xe1o phao, ng\u1ed3i y\xean v\xe0 \u0111\u1ec3 tr\u1ebb ng\u1ed3i c\u1ea1nh ng\u01b0\u1eddi l\u1edbn.\n\nApp ch\u01b0a c\xf3 th\xf4ng tin c\u1ee7a t\u1eebng ca n\xf4. Tr\u01b0\u1edbc khi l\xean, b\u1ea1n h\u1ecfi ng\u01b0\u1eddi ch\u1ea1y ca n\xf4 c\xf3 \u0111\u1ee7 \xe1o phao kh\xf4ng, c\xf3 c\u1ee1 cho tr\u1ebb em kh\xf4ng.","On the ferry or boat, wear a life jacket, stay seated and keep children next to an adult.\n\nThe app has no details about each boat. Before you get on, ask the boat owner if there are enough life jackets, including child sizes.")
B.aGt=new A.c("Hang C\xe2u","Hang C\xe2u")
B.aGw=new A.c("G\u1ecfi t\u1ecfi l\xe0m t\u1eeb ng\u1ecdn v\xe0 c\xe2y t\u1ecfi non, tr\u1ee5ng nhanh r\u1ed3i tr\u1ed9n v\u1edbi \u0111\u1eadu ph\u1ed9ng v\xe0 n\u01b0\u1edbc m\u1eafm chua ng\u1ecdt. V\u1ecb th\u01a1m m\xf9i t\u1ecfi nh\u01b0ng kh\xf4ng cay g\u1eaft. G\u1ecfi rong bi\u1ec3n tr\u1ed9n rong t\u01b0\u01a1i theo c\xe1ch g\u1ea7n gi\u1ed1ng.","Garlic salad uses young garlic shoots, blanched and mixed with peanuts and a sweet and sour fish sauce. It smells of garlic but is not hot. Seaweed salad is made much the same way with fresh seaweed.")
B.aGx=new A.c("C\u1ed5ng c\u1ea3ng B\u1ebfn \u0110\xecnh c\xf3 nhi\u1ec1u xe \xf4m. M\xecnh ch\u01b0a c\xf3 s\u1ed1 c\u1ee7a h\xe3ng taxi n\xe0o tr\xean \u0111\u1ea3o.\n\nXe \u0111i\u1ec7n c\xf3 t\xe0i x\u1ebf ch\u1edf quanh \u0111\u1ea3o th\xec c\xf3 s\u1ed1 trong app.","There are many motorbike taxis at the gate of B\u1ebfn \u0110\xecnh port. I do not have a number for a car taxi on the island.\n\nThe app has the number of an electric cart with a driver that goes around the island.")
B.aGz=new A.c("C\u1ea3ng Sa K\u1ef3 c\xe1ch s\xe2n bay Chu Lai kho\u1ea3ng 42 km. N\xean ch\u1ecdn chuy\u1ebfn bay mu\u1ed9n h\u01a1n gi\u1edd t\xe0u c\u1eadp c\u1ea3ng v\xe0i ti\u1ebfng.\n\nT\u1eeb th\xe1ng 9 \u0111\u1ebfn th\xe1ng 2 t\xe0u hay d\u1eebng v\xec s\xf3ng. M\xf9a n\xe0y n\xean v\u1ec1 \u0111\u1ea5t li\u1ec1n tr\u01b0\u1edbc ng\xe0y bay m\u1ed9t h\xf4m.","Sa K\u1ef3 port is about 42 km from Chu Lai airport. Choose a flight several hours after your ferry arrives.\n\nFrom September to February ferries often stop because of waves. In that season, return to the mainland the day before you fly.")
B.aGA=new A.c("T\u1ecfi tr\u1ed3ng t\u1eeb kho\u1ea3ng th\xe1ng 9 \xe2m l\u1ecbch v\xe0 thu ho\u1ea1ch kho\u1ea3ng th\xe1ng Gi\xeang \xe2m l\u1ecbch, t\u1ee9c ch\u1eebng th\xe1ng 2 \u0111\u1ebfn th\xe1ng 3 d\u01b0\u01a1ng l\u1ecbch. L\xfac \u0111\xf3 kh\u1eafp \u0111\u1ed3ng ph\u01a1i t\u1ecfi, ch\u1ee5p \u1ea3nh r\u1ea5t \u0111\u1eb9p.","Garlic is planted around the 9th lunar month and harvested around the 1st, which is about February to March. The fields are full of drying garlic then and make great photos.")
B.aGC=new A.c("B\u1ea1n h\u1ecfi n\u01a1i \u0111ang \u1edf, nhi\u1ec1u nh\xe0 c\xf3 xe cho kh\xe1ch m\u01b0\u1ee3n. \u0110\u01b0\u1eddng ven bi\u1ec3n \xedt d\u1ed1c, c\xf2n \u0111\u01b0\u1eddng l\xean Th\u1edbi L\u1edbi r\u1ea5t d\u1ed1c.","Ask the place where you are staying. The coast road is mostly flat, but the road up Th\u1edbi L\u1edbi is very steep.")
B.aGF=new A.c("V\u1ecb tr\xed ch\u1ec9 d\xf9ng tr\xean m\xe1y b\u1ea1n, kh\xf4ng l\u01b0u v\xe0 kh\xf4ng g\u1eedi \u0111i.","Your location is only used on your phone. It is not saved or sent.")
B.aGG=new A.c("B\u1ea1n g\u1ecdi c\xe1c homestay h\u1ecfi, c\xf3 nh\xe0 nh\u1eadn kh\xe1ch \u0111i l\u1ebb ho\u1eb7c nh\xf3m ng\u1ee7 chung.","Call the homestays and ask, some take single travellers or groups in a shared room.")
B.aGH=new A.c("M\xecnh ch\u01b0a c\xf3 th\xf4ng tin n\xe0o v\u1ec1 c\xe1 m\u1eadp \u1edf b\xe3i t\u1eafm L\xfd S\u01a1n. \u0110i\u1ec1u n\xean \u0111\u1ec3 \xfd h\u01a1n l\xe0 s\xf3ng, d\xf2ng ch\u1ea3y, \u0111\xe1 s\u1eafc, c\u1ea7u gai v\xe0 s\u1ee9a.\n\nCh\u1ec9 t\u1eafm \u1edf b\xe3i c\xf3 ng\u01b0\u1eddi, v\xe0 h\u1ecfi ng\u01b0\u1eddi d\xe2n tr\u01b0\u1edbc khi xu\u1ed1ng n\u01b0\u1edbc.","I have no reports of sharks at the beaches here. Waves, currents, sharp rocks, sea urchins and jellyfish matter more.\n\nOnly swim where other people do, and ask local people first.")
B.aGL=new A.c("U\u1ed1ng thu\u1ed1c ch\u1ed1ng say 30 ph\xfat tr\u01b0\u1edbc khi l\xean t\xe0u v\xe0 ng\u1ed3i gi\u1eefa t\xe0u, ch\u1ed7 \u0111\xf3 \xedt l\u1eafc nh\u1ea5t. Nh\xecn ra \u0111\u01b0\u1eddng ch\xe2n tr\u1eddi, \u0111\u1eebng nh\xecn \u0111i\u1ec7n tho\u1ea1i.","Take seasickness medicine 30 minutes before boarding and sit in the middle of the boat, where it moves least. Look at the horizon, not at your phone.")
B.aH1=new A.c("C\xe1c \u0111i\u1ec3m ngo\xe0i tr\u1eddi v\xe0 \u0111\xecnh, ch\xf9a trong app kh\xf4ng ghi v\xe9 v\xe0o c\u1eeda. \u1ede n\u01a1i th\u1edd t\u1ef1 c\xf3 th\xf9ng c\xf4ng \u0111\u1ee9c, t\xf9y b\u1ea1n.\n\nV\xe0i ch\u1ed7 t\u01b0 nh\xe2n d\u1ef1ng \u0111\u1ec3 ch\u1ee5p \u1ea3nh c\xf3 thu v\xe0i ngh\xecn \u0111\u1ed3ng, nh\u01b0 c\u1ea7u T\xecnh Y\xeau \u1edf \u0110\u1ea3o B\xe9. Th\u1ea5y b\u1ea3ng gi\xe1 th\xec h\u1ecfi tr\u01b0\u1edbc khi v\xe0o.","The outdoor sights and temples in the app list no entrance fee. Temples have a donation box, it is up to you.\n\nA few private photo spots charge a small fee, such as the Love Bridge on \u0110\u1ea3o B\xe9. Ask first if you see a price board.")
B.aH9=new A.c("R\u1eddi kh\u1ecfi ch\u1ed7 \u0111\xf3, gi\u1eef y\xean v\u1ebft \u0111au v\xe0 t\u1edbi Trung t\xe2m Y t\u1ebf g\u1ea7n c\u1ea3ng B\u1ebfn \u0110\xecnh \u0111\u1ec3 \u0111\u01b0\u1ee3c x\u1eed l\xfd. \u0110\u1eebng t\u1ef1 r\u1ea1ch hay ch\xe0 m\u1ea1nh l\xean v\u1ebft th\u01b0\u01a1ng.\n\nKh\xf3 th\u1edf, s\u01b0ng m\u1eb7t, cho\xe1ng ho\u1eb7c n\u1ed5i m\u1ec1 \u0111ay kh\u1eafp ng\u01b0\u1eddi: g\u1ecdi 115 ngay.","Move away, keep the sore spot still and go to the Medical Center near B\u1ebfn \u0110\xecnh port. Do not cut or rub the wound.\n\nTrouble breathing, a swollen face, dizziness or a rash all over: call 115 now.")
B.aHc=new A.c("\u0110\u1ea3o d\xf9ng \u0111i\u1ec7n 220V nh\u01b0 \u0111\u1ea5t li\u1ec1n, \u1ed5 c\u1eafm hai ch\xe2n. M\xe1y s\u1ea5y, s\u1ea1c \u0111i\u1ec7n tho\u1ea1i d\xf9ng b\xecnh th\u01b0\u1eddng. N\xean mang th\xeam s\u1ea1c d\u1ef1 ph\xf2ng, ph\xf2ng khi c\xfap \u0111i\u1ec7n.\n\nC\u1ea7n m\xe1y s\u1ea5y t\xf3c th\xec h\u1ecfi tr\u01b0\u1edbc n\u01a1i \u1edf c\xf3 s\u1eb5n kh\xf4ng.","The power is 220 V, 50 Hz, the same as the rest of Vietnam. Sockets take two-pin plugs (types A and C), so bring an adapter for other plugs. A power bank helps in a power cut.\n\nAsk your stay if it has a hair dryer.")
B.aHd=new A.c("T\xe0u cao t\u1ed1c ch\u1ea1y t\u1eeb c\u1ea3ng Sa K\u1ef3 (\u0111\u1ea5t li\u1ec1n) v\xe0 c\u1eadp c\u1ea3ng B\u1ebfn \u0110\xecnh tr\xean \u0110\u1ea3o L\u1edbn. C\u1ed5ng c\u1ea3ng c\xf3 xe \xf4m v\xe0 ch\u1ed7 cho thu\xea xe m\xe1y.","Speedboats leave from Sa K\u1ef3 port on the mainland and arrive at B\u1ebfn \u0110\xecnh port on the main island. There are motorbike taxis and rentals at the gate.")
B.aHs=new A.c("gi\xe1 cua hu\u1ef3nh \u0111\u1ebf v\xe0 t\xf4m h\xf9m h\xf4m nay","today's prices of hu\u1ef3nh \u0111\u1ebf crab and lobster")
B.aHA=new A.c("ch\u1ed7 c\u1eafm tr\u1ea1i","camping places")
B.aHI=new A.c("C\xf3. H\u1ea3i s\u1ea3n kh\xf4 b\xe1n \u1edf ch\u1ee3 An V\u0129nh, g\u1ea7n b\u01b0u \u0111i\u1ec7n, v\xe0 \u1edf c\xe1c c\u1eeda h\xe0ng \u0111\u1eb7c s\u1ea3n. Ch\u1ecdn h\xe0ng c\xf3 nh\xe3n ghi n\u01a1i s\u1ea3n xu\u1ea5t v\xe0 h\u1ea1n d\xf9ng, h\u1ecfi gi\xe1 theo kg.","Yes. Dried seafood is sold at the market in An V\u0129nh, near the post office, and in local product shops. Choose packs with the producer and use-by date, and ask the price per kilo.")
B.aHJ=new A.c("\u0110\xf4ng nh\u1ea5t l\xe0 d\u1ecbp 30/4\u20131/5 v\xe0 th\xe1ng 6\u20137. L\xfac \u0111\xf3 n\xean \u0111\u1eb7t ph\xf2ng v\xe0 v\xe9 t\xe0u tr\u01b0\u1edbc 2\u20134 tu\u1ea7n.\n\nTh\xe1ng 9 \u0111\u1ebfn th\xe1ng 11 v\u1eafng kh\xe1ch v\xe0 gi\xe1 ph\xf2ng th\u1ea5p h\u01a1n, nh\u01b0ng s\xf3ng l\u1edbn.","The busiest times are 30 April to 1 May and June to July. Book rooms and ferry tickets 2 to 4 weeks ahead.\n\nSeptember to November is quiet and rooms cost less, but the sea is rougher.")
B.aHN=new A.c("ch\u1ed7 thu\xea \xf4 t\xf4","car rental")
B.aHP=new A.c("\u0110\u1ea3o B\xe9 c\xf3 xe \u0111i\u1ec7n, xe tuk tuk v\xe0 xe \xf4m ch\u1edd \u1edf b\u1ebfn, kho\u1ea3ng 50.000\u0111 m\u1ed9t l\u01b0\u1ee3t. \u0110\u1ea3o nh\u1ecf n\xean \u0111i b\u1ed9 c\u0169ng \u0111\u01b0\u1ee3c, nh\u1edb mang n\u01b0\u1edbc v\xe0 m\u0169.","\u0110\u1ea3o B\xe9 has electric carts, tuk tuks and motorbike taxis at the pier, about 50,000 VND a ride. It is small enough to walk too, with water and a hat.")
B.aHQ=new A.c("\u0110i b\u1ed9 \u0111\u01b0\u1ee3c, nh\u01b0ng h\u1ebft m\u1ed9t v\xf2ng \u0110\u1ea3o L\u1edbn th\xec d\xe0i v\xe0 n\u1eafng. N\xean \u0111i t\u1eebng \u0111o\u1ea1n ven bi\u1ec3n, s\xe1ng s\u1edbm ho\u1eb7c chi\u1ec1u m\xe1t, r\u1ed3i \u0111i xe cho c\xe1c n\u01a1i xa.\n\n\u0110\u01b0\u1eddng ven bi\u1ec3n kh\xf4ng c\xf3 v\u1ec9a h\xe8 \u1edf m\u1ecdi ch\u1ed7: \u0111i s\xe1t l\u1ec1, mang n\u01b0\u1edbc v\xe0 m\u0169.","You can walk, but the whole loop of the main island is long and sunny. Walk parts of the coast early or late in the day and ride to the far places.\n\nThe coast road does not have a pavement everywhere, so keep to the side and bring water and a hat.")
B.aHS=new A.c("App ch\u01b0a c\xf3 qu\xe1n \u0103n n\xe0o tr\xean \u0110\u1ea3o B\xe9. Tr\xean \u0111\u1ea3o c\xf3 nh\xe0 d\xe2n n\u1ea5u c\u01a1m, h\u1ea3i s\u1ea3n cho kh\xe1ch, n\xean nh\u1edd ng\u01b0\u1eddi ch\u1ea1y ca n\xf4 ho\u1eb7c n\u01a1i \u1edf \u0111\u1eb7t tr\u01b0\u1edbc khi sang.\n\nH\u1ecfi gi\xe1 tr\u01b0\u1edbc khi g\u1ecdi m\xf3n, v\xe0 mang theo n\u01b0\u1edbc u\u1ed1ng, ti\u1ec1n m\u1eb7t.","The app has no places to eat on \u0110\u1ea3o B\xe9 yet. Families there cook rice and seafood for visitors, so ask the boat owner or your stay to order before you cross.\n\nAsk the price first, and bring water and cash.")
B.aHX=new A.c("Ng\u01b0ng \u0103n, b\xecnh t\u0129nh. \u0110\u1eebng nu\u1ed1t c\u01a1m, \u0111\u1eebng m\xf3c h\u1ecdng, v\xec x\u01b0\u01a1ng c\xf3 th\u1ec3 c\u1eafm s\xe2u h\u01a1n. T\u1edbi Trung t\xe2m Y t\u1ebf Qu\xe2n d\xe2n y \u0111\u1ec3 b\xe1c s\u0129 g\u1eafp ra.\n\nKh\xf3 th\u1edf, t\xedm t\xe1i, kh\xf4ng n\xf3i \u0111\u01b0\u1ee3c: g\u1ecdi 115 ngay v\xe0 nh\u1edd ng\u01b0\u1eddi b\xean c\u1ea1nh v\u1ed7 l\u01b0ng, \xe9p b\u1ee5ng n\u1ebfu h\u1ecd bi\u1ebft c\xe1ch.","Stop eating and stay calm. Do not swallow rice or reach into your throat, as the bone can go deeper. Go to the Medical Center so that a doctor can remove it.\n\nIf you cannot breathe or speak, call 115 now and ask somebody who knows first aid for back blows and abdominal thrusts.")
B.aI0=new A.c("nh\xe0 c\u1ed5","old houses")
B.aI1=new A.c("M\xecnh ch\u01b0a c\xf3 s\u1ed1 li\u1ec7u v\u1ec1 tr\u1ed9m c\u1eafp tr\xean \u0111\u1ea3o. C\u1ee9 gi\u1eef \u0111\u1ed3 nh\u01b0 \u1edf n\u01a1i kh\xe1c: kh\xf3a xe, r\xfat ch\xeca, kh\xf4ng \u0111\u1ec3 v\xed v\xe0 \u0111i\u1ec7n tho\u1ea1i tr\xean xe hay tr\xean b\xe3i.\n\n\u0110i\u1ec1u d\u1ec5 g\u1eb7p nguy h\u01a1n l\xe0 \u0111\u01b0\u1eddng d\u1ed1c, \u0111\xe1 tr\u01a1n, s\xf3ng v\xe0 leo tr\xe8o \u1edf m\xe9p v\xe1ch. C\u1ea7n gi\xfap th\xec g\u1ecdi c\xf4ng an 113.","I have no crime figures for the island. Look after your things as anywhere else: lock the bike, take the key, and leave no wallet or phone on the bike or the beach.\n\nThe bigger dangers are steep roads, slippery rocks, waves and cliff edges. Ride slowly and call the police at 113 if you need help.")
B.aI5=new A.c("B\u1ea1n g\u1ecdi qu\xe1n h\u1ecfi tr\u01b0\u1edbc xem c\xf3 m\xf3n rau, \u0111\u1eadu h\u0169 n\u1ea5u ri\xeang kh\xf4ng. D\u1ecbp r\u1eb1m, h\u1ecfi th\xeam \u1edf c\xe1c ch\xf9a.","Call a restaurant first and ask for vegetable or tofu dishes.")
B.aI7=new A.c("Gi\xe1 \u0111\u1ed5i theo m\xf9a v\xe0 lo\u1ea1i c\u1ee7, t\u1ecfi c\xf4 \u0111\u01a1n \u0111\u1eaft h\u01a1n t\u1ecfi th\u01b0\u1eddng. B\u1ea1n h\u1ecfi v\xe0i n\u01a1i \u1edf ch\u1ee3 r\u1ed3i h\xe3y mua, v\xe0 h\u1ecfi gi\xe1 theo kg.","The price changes with the season and type, and lonely garlic costs more. Compare a few sellers at the market and ask per kilo.")
B.aIg=new A.c("Quay l\u1ea1i ngay n\u01a1i v\u1eeba \u0111i qua, v\xe0 g\u1ecdi ch\u1ed7 \u1edf, qu\xe1n, ch\u1ee7 xe ho\u1eb7c c\u1ea3ng \u0111\u1ec3 h\u1ecfi. Kh\xf4ng th\u1ea5y th\xec b\xe1o C\xf4ng an L\xfd S\u01a1n.\n\nM\u1ea5t th\u1ebb ng\xe2n h\xe0ng: g\u1ecdi ng\xe2n h\xe0ng kh\xf3a th\u1ebb tr\u01b0\u1edbc. M\u1ea5t gi\u1ea5y t\u1edd: xin c\xf4ng an x\xe1c nh\u1eadn \u0111\u1ec3 c\xf2n mua v\xe9 t\xe0u v\u1ec1.","Go back to where you last were, and call your stay, the restaurant, the bike owner or the port. If it is not found, tell L\xfd S\u01a1n police.\n\nLost bank card: call the bank to block it first. Lost passport: get a police report and call your embassy. You need papers to buy the ferry ticket back.")
B.aIh=new A.c("\u0111\u01b0\u1eddng c\u1ea5m xe tr\xean \u0111\u1ea3o","roads closed to vehicles")
B.aIC=new A.c("Ng\u01b0\u1eddi Vi\u1ec7t \u0111i du l\u1ecbch L\xfd S\u01a1n kh\xf4ng ph\u1ea3i xin gi\u1ea5y ph\xe9p. B\u1ea1n mang c\u0103n c\u01b0\u1edbc \u0111\u1ec3 mua v\xe9 v\xe0 l\xean t\xe0u.\n\nKh\xe1ch n\u01b0\u1edbc ngo\xe0i n\xean g\u1ecdi h\u1ecfi \u0110\u1ed3n Bi\xean ph\xf2ng tr\u01b0\u1edbc khi \u0111i.","Vietnamese visitors do not need a permit, only an ID card for the ferry.\n\nForeign visitors should bring a passport with a valid visa and ask the border guard before the trip.")
B.aIJ=new A.c('App ch\u1ea1y ngay trong tr\xecnh duy\u1ec7t c\u1ee7a iPhone, Android v\xe0 m\xe1y t\xednh, kh\xf4ng c\u1ea7n t\u1ea3i t\u1eeb c\u1eeda h\xe0ng \u1ee9ng d\u1ee5ng.\n\n\u2022 iPhone: m\u1edf b\u1eb1ng Safari, b\u1ea5m Chia s\u1ebb, ch\u1ecdn "Th\xeam v\xe0o MH ch\xednh"\n\u2022 Android: m\u1edf b\u1eb1ng Chrome, b\u1ea5m d\u1ea5u ba ch\u1ea5m, ch\u1ecdn "Th\xeam v\xe0o m\xe0n h\xecnh ch\xednh"','The app runs in the browser of an iPhone, Android phone or computer. There is nothing to download from an app store.\n\n\u2022 iPhone: open it in Safari, tap Share, then "Add to Home Screen"\n\u2022 Android: open it in Chrome, tap the three dots, then "Add to Home screen"')
B.aIO=new A.c("\u0110\u1ec3 \xfd bi\u1ec3n b\xe1o, nh\u1ea5t l\xe0 \u1edf d\u1ed1c Th\u1edbi L\u1edbi, khu qu\xe2n s\u1ef1 v\xe0 l\u1ed1i v\xe0o ru\u1ed9ng. Th\u1ea5y bi\u1ec3n c\u1ea5m th\xec \u0111\u1ec3 xe b\xean ngo\xe0i r\u1ed3i \u0111i b\u1ed9.","Watch for signs, mostly on the Th\u1edbi L\u1edbi road, near military areas and on field paths. Where vehicles are banned, park outside and walk.")
B.aIW=new A.c("B\u1ea1n xem tr\u1eddi v\xe0 s\xf3ng tr\u01b0\u1edbc, r\u1ed3i ch\u1ecdn:\n\n\u2022 Tr\u1eddi \u0111\u1eb9p, bi\u1ec3n \xeam: sang \u0110\u1ea3o B\xe9 t\u1eafm bi\u1ec3n\n\u2022 Tr\u1eddi \u0111\u1eb9p, c\xf3 s\xf3ng: v\xf2ng \u0110\u1ea3o L\u1edbn, l\xean Th\u1edbi L\u1edbi, chi\u1ec1u ra C\u1ed5ng T\xf2 V\xf2\n\u2022 M\u01b0a: Ch\xf9a Hang, Nh\xe0 tr\u01b0ng b\xe0y Ho\xe0ng Sa, qu\xe1n n\u01b0\u1edbc","Check the sky and the waves first, then choose:\n\n\u2022 Fine day, calm sea: cross to \u0110\u1ea3o B\xe9 for a swim\n\u2022 Fine day, some waves: ride around the main island, go up Th\u1edbi L\u1edbi, and see the sunset at T\xf2 V\xf2 Gate\n\u2022 Rain: Ch\xf9a Hang, the Ho\xe0ng Sa museum, a drinks shop")
B.aJ3=new A.c("B\u1ea1n s\u1ea1c \u1edf n\u01a1i \u0111ang \u1edf, ho\u1eb7c xin s\u1ea1c nh\u1edd khi ng\u1ed3i qu\xe1n. \u0110i c\u1ea3 ng\xe0y th\xec mang s\u1ea1c d\u1ef1 ph\xf2ng, \u0111\u1eebng \u0111\u1ec3 \u0111\xe8n m\xe0n h\xecnh s\xe1ng qu\xe1.\n\nApp c\xf3 b\u1ea3n \u0111\u1ed3 v\xe0 thuy\u1ebft minh d\xf9ng khi m\u1ea5t m\u1ea1ng, nh\u01b0ng m\xe1y v\u1eabn c\u1ea7n pin.","Charge at your stay, or ask at a caf\xe9 while you sit there. For a full day out, carry a power bank and turn the screen brightness down.\n\nThe map and audio guides work offline, but the phone still needs battery.")
B.aJd=new A.c("App mi\u1ec5n ph\xed, kh\xf4ng thu ti\u1ec1n v\xe0 kh\xf4ng b\xe1n v\xe9. App c\u0169ng kh\xf4ng c\xf3 qu\u1ea3ng c\xe1o.","The app is free. It does not take payments, sell tickets or show ads.")
B.aJe=new A.c("B\u1ea1n h\u1ecfi n\u01a1i \u0111ang \u1edf, nhi\u1ec1u nh\xe0 nh\u1eadn gi\u1eb7t ho\u1eb7c cho m\u01b0\u1ee3n m\xe1y gi\u1eb7t. N\u01b0\u1edbc ng\u1ecdt tr\xean \u0111\u1ea3o hi\u1ebfm n\xean c\xf3 th\u1ec3 t\xednh ph\xed.","Ask the place where you stay. Many wash clothes or lend a machine. Fresh water is scarce, so they may charge for it.")
B.aJo=new A.c("C\xf3 n\u01a1i ch\u1ec9 nh\u1eadn ti\u1ec1n m\u1eb7t, n\xean mang theo \u0111\u1ee7.","Some places only take cash, so bring enough.")
B.aJw=new A.c("Gi\u1edd t\xe0u c\u1ea7n ki\u1ec3m tra l\u1ea1i v\u1edbi c\u1ea3ng Sa K\u1ef3.","Please check with Sa K\u1ef3 port for ferry times.")
B.aJy=new A.c("M\xecnh ch\u01b0a c\xf3 gi\u1ea3i ngh\u0129a ch\u1eafc ch\u1eafn cho t\xean L\xfd S\u01a1n. T\xean x\u01b0a d\xe2n gian quen g\u1ecdi l\xe0 C\xf9 Lao R\xe9, t\u1ee9c h\xf2n \u0111\u1ea3o c\xf3 nhi\u1ec1u c\xe2y r\xe9.","I do not have a sure meaning for the name L\xfd S\u01a1n. The old folk name is C\xf9 Lao R\xe9, the island of r\xe9 plants.")
B.Me=new A.c("C\u1ea7n ki\u1ec3m tra l\u1ea1i v\u1edbi c\u1ea3ng Sa K\u1ef3.","Please check with Sa K\u1ef3 port.")
B.aJG=new A.c("\u0110\u1eebng b\u1ebb hay mang san h\xf4 v\u1ec1: ph\xe1p lu\u1eadt b\u1ea3o v\u1ec7 san h\xf4, v\xe0 san h\xf4 m\u1ecdc l\u1ea1i r\u1ea5t ch\u1eadm. \u0110\xe1 n\xfai l\u1eeda v\xe0 c\xe1t c\u0169ng n\xean \u0111\u1ec3 l\u1ea1i cho \u0111\u1ea3o.\n\nMu\u1ed1n c\xf3 qu\xe0, b\u1ea1n mua t\u1ecfi, h\xe0nh, rong bi\u1ec3n ho\u1eb7c b\xe1nh \xedt l\xe1 gai.","Do not break or take coral home. It is protected by law and grows back very slowly. Please leave the volcanic rock and sand on the island too.\n\nFor a souvenir, buy garlic, shallots, seaweed or ramie leaf cakes.")
B.aJI=new A.c("M\xecnh l\xe0 tr\u1ee3 l\xfd t\u1ef1 \u0111\u1ed9ng c\u1ee7a app L\xfd S\u01a1n Go, kh\xf4ng ph\u1ea3i ng\u01b0\u1eddi th\u1eadt. M\xecnh tr\u1ea3 l\u1eddi t\u1eeb d\u1eef li\u1ec7u trong app: l\u1ecbch t\xe0u c\u1ee7a c\u1ea3ng, \u0111i\u1ec3m \u0111\u1ebfn, n\u01a1i \u1edf, qu\xe1n \u0103n, b\u1ea3n \u0111\u1ed3, c\u1ea9m nang, ng\xe0y \xe2m l\u1ecbch, l\u1ec5 h\u1ed9i v\xe0 tin m\u1edbi m\u1ed7i ng\xe0y. C\xe2u n\xe0o app ch\u01b0a c\xf3 th\xec m\xecnh n\xf3i l\xe0 ch\u01b0a c\xf3.","I am the automatic assistant of the L\xfd S\u01a1n Go app, not a real person. I answer from the data in the app: the port schedule, sights, stays, food, the map, the guidebook, festivals and daily news. When the app does not know something, I say so.")
B.aJV=new A.c("App c\u1ea7n quy\u1ec1n d\xf9ng v\u1ecb tr\xed:\n\n\u2022 M\u1edf B\u1ea3n \u0111\u1ed3, b\u1ea5m n\xfat v\u1ecb tr\xed r\u1ed3i ch\u1ecdn Cho ph\xe9p\n\u2022 \u0110\xe3 l\u1ee1 ch\u1ecdn Kh\xf4ng: v\xe0o c\xe0i \u0111\u1eb7t c\u1ee7a tr\xecnh duy\u1ec7t, t\xecm quy\u1ec1n V\u1ecb tr\xed c\u1ee7a trang n\xe0y v\xe0 b\u1eadt l\u1ea1i\n\u2022 Ra ch\u1ed7 tho\xe1ng v\xe0 ch\u1edd m\u1ed9t l\xe1t, trong nh\xe0 hay hang \u0111\xe1 th\xec \u0111\u1ecbnh v\u1ecb k\xe9m","The app needs permission to use your location:\n\n\u2022 Open the Map, tap the location button and choose Allow\n\u2022 If you chose Block before, open your browser settings, find Location for this site and turn it on\n\u2022 Go outside and wait a moment, GPS is weak indoors and in caves")
B.aJW=new A.c("ch\u1ed7 thu\xea xe \u0111\u1ea1p","bicycle rental")
B.aJZ=new A.c('T\xean c\u0169 c\u1ee7a L\xfd S\u01a1n l\xe0 C\xf9 Lao R\xe9. "C\xf9 lao" l\xe0 h\xf2n \u0111\u1ea3o. C\xe2y r\xe9 t\u1eebng m\u1ecdc d\xe0y tr\xean \u0111\u1ea3o, v\xe0 c\xf3 m\u1eb7t trong chuy\u1ec7n k\u1ec3 v\u1ec1 nh\u1eefng ng\u01b0\u1eddi Vi\u1ec7t \u0111\u1ea7u ti\xean ra \u0111\xe2y l\u1eadp l\xe0ng.','The old name of L\xfd S\u01a1n is C\xf9 Lao R\xe9. "C\xf9 lao" means island. R\xe9, a plant of the ginger family, once grew thickly here, and it appears in the story of the first Vietnamese settlers.')
B.aK1=new A.c("\u0110\u1ea3o B\xe9 \u0111ang th\u1eed h\u1ea1n ch\u1ebf t\xfai ni l\xf4ng. B\u1ea1n mang b\xecnh n\u01b0\u1edbc v\xe0 t\xfai v\u1ea3i, r\u1ed3i \u0111em r\xe1c v\u1ec1 \u0110\u1ea3o L\u1edbn b\u1ecf \u0111\xfang ch\u1ed7.","\u0110\u1ea3o B\xe9 is trying to cut down on plastic bags. Bring a water bottle and a cloth bag, and take your trash back to the main island.")
B.aK5=new A.c("M\u1ed9t ng\xe0y cho hai ng\u01b0\u1eddi:\n\n\u2022 \u0110\xf3n b\xecnh minh \u1edf H\xf2n M\xf9 Cu\n\u2022 Ch\u1ea1y xe v\xf2ng \u0111\u1ea3o, d\u1eebng \u1edf Hang C\xe2u v\xe0 ru\u1ed9ng t\u1ecfi\n\u2022 Ng\u1eafm ho\xe0ng h\xf4n \u1edf C\u1ed5ng T\xf2 V\xf2, r\u1ed3i \u0103n h\u1ea3i s\u1ea3n\n\nC\xf3 th\xeam m\u1ed9t ng\xe0y th\xec sang \u0110\u1ea3o B\xe9 t\u1eafm bi\u1ec3n, ng\u1ee7 l\u1ea1i m\u1ed9t \u0111\xeam cho y\xean t\u0129nh.","A day for two:\n\n\u2022 Sunrise at H\xf2n M\xf9 Cu\n\u2022 A ride around the island with stops at Hang C\xe2u and the garlic fields\n\u2022 Sunset at T\xf2 V\xf2 Gate, then seafood\n\nWith one more day, cross to \u0110\u1ea3o B\xe9 for a swim and a quiet night.")
B.aK6=new A.c("ru\u1ed9ng t\u1ecfi","garlic fields")
B.aKp=new A.c("ti\u1ec1n hi\u1ec1n","founders")
B.aKr=new A.c("Trang L\u1ecbch t\xe0u c\xf3 ghi s\u1ed1 gh\u1ebf c\xf2n khi c\u1ea3ng \u0111\u01b0a l\xean. Mu\u1ed1n ch\u1eafc th\xec g\u1ecdi c\u1ea3ng.","The ferry page shows the seats left when the port lists them. Call the port to be sure.")
B.aKs=new A.c("V\xe0o ch\u1ed7 m\xe1t, l\xe0m d\u1ecbu da b\u1eb1ng n\u01b0\u1edbc m\xe1t ho\u1eb7c kh\u0103n \u01b0\u1edbt, u\u1ed1ng nhi\u1ec1u n\u01b0\u1edbc. B\xf4i kem d\u01b0\u1ee1ng \u1ea9m ho\u1eb7c nha \u0111am, \u0111\u1eebng b\xf4i kem \u0111\xe1nh r\u0103ng v\xe0 \u0111\u1eebng l\xe0m v\u1ee1 ch\u1ed7 ph\u1ed3ng.\n\nPh\u1ed3ng nhi\u1ec1u, s\u1ed1t, ch\xf3ng m\u1eb7t th\xec t\u1edbi Trung t\xe2m Y t\u1ebf.","Get into the shade, cool the skin with water or a wet towel, and drink plenty. Use a moisturiser or aloe, and do not break the blisters.\n\nIf you have many blisters, a fever or feel dizzy, go to the Medical Center.")
B.aKz=new A.c("\u0111\u1eb7c khu L\xfd S\u01a1n","L\xfd S\u01a1n special zone")
B.aKE=new A.c("\u0110\u01b0\u1ee3c, nh\u01b0ng \u0111\u1ee9ng tr\xean \u0111\u01b0\u1eddng ho\u1eb7c b\u1edd ru\u1ed9ng. \u0110\u1eebng gi\u1eabm l\xean lu\u1ed1ng t\u1ecfi, \u0111\u1eebng nh\u1ed5 t\u1ecfi. Mu\u1ed1n v\xe0o ru\u1ed9ng th\xec xin ph\xe9p ng\u01b0\u1eddi \u0111ang l\xe0m.","Yes, from the road or the edge of the field. Do not step on the rows or pull up garlic. Ask the farmer before you walk in.")
B.aKH=new A.c("gi\xe1 t\u1ecfi, h\xe0nh v\xe0 \u0111\u1eb7c s\u1ea3n h\xf4m nay","today's prices of garlic and other local products")
B.aKL=new A.c("Hang C\xf2 \u1edf b\u1edd nam \u0110\u1ea3o L\u1edbn, th\xf4n T\xe2y An H\u1ea3i, g\u1ea7n \u0111\xe1 B\xe0n Th\u1ea1ch.\n\nChuy\u1ec7n k\u1ec3 ng\xe0y x\u01b0a hai l\xe0ng An V\u0129nh v\xe0 An H\u1ea3i \u0111ua ghe \u0111\u1ec3 chia ranh. M\u1ed9t b\xean \u0111i t\u1eeb Hang C\xf2, m\u1ed9t b\xean \u0111i t\u1eeb gi\u1ebfng X\xf3 La, g\u1eb7p nhau \u1edf \u0111\xe2u th\xec l\u1ea5y \u0111\xf3 l\xe0m ranh.","Hang C\xf2 is a cave on the south shore of the main island, in T\xe2y An H\u1ea3i hamlet.\n\nIn a local story, the two villages set their border with a boat race. One side left from Hang C\xf2, the other from X\xf3 La well, and the border was where they met.")
B.aKO=new A.c("M\xf9a r\xeau xanh t\u1eeb kho\u1ea3ng cu\u1ed1i th\xe1ng 12 \u0111\u1ebfn th\xe1ng 4. \u0110\u1eb9p nh\u1ea5t l\xe0 \u1edf Hang C\xe2u, l\xfac n\u01b0\u1edbc r\xfat v\xe0 n\u1eafng s\u1edbm.\n\nR\xeau r\u1ea5t tr\u01a1n: mang gi\xe0y b\xe1m t\u1ed1t, \u0111i s\xe1t b\u1edd, \u0111\u1eebng quay l\u01b0ng ra bi\u1ec3n khi ch\u1ee5p \u1ea3nh.","The green moss season runs from about late December to April. Hang C\xe2u is the best place, at low tide in the early sun.\n\nMoss is very slippery. Wear shoes with a good grip, stay close to the shore and never turn your back to the sea for a photo.")
B.aKV=new A.c("L\xfd S\u01a1n c\xe1ch c\u1ea3ng Sa K\u1ef3 kho\u1ea3ng 15 h\u1ea3i l\xfd, g\u1ea7n 28 km. Kh\xe1ch \u0111i t\xe0u cao t\u1ed1c t\u1eeb c\u1ea3ng n\xe0y ra \u0111\u1ea3o.","L\xfd S\u01a1n is about 15 nautical miles, almost 28 km, from Sa K\u1ef3 port. Visitors take the speedboat from there.")
B.aKW=new A.c("M\xecnh ch\u1ea1y ngay tr\xean m\xe1y b\u1ea1n, c\xe2u h\u1ecfi kh\xf4ng g\u1eedi \u0111i \u0111\xe2u.","I run on your phone. Your questions are not sent anywhere.")
B.aL0=new A.c('M\u1edf tab C\xe1 nh\xe2n, b\u1ea5m v\xe0o t\xean c\u1ee7a b\u1ea1n, r\u1ed3i b\u1ea5m "Xo\xe1 t\xe0i kho\u1ea3n". B\u1ea3n sao tr\xean m\xe1y ch\u1ee7 b\u1ecb xo\xe1, d\u1eef li\u1ec7u tr\xean m\xe1y n\xe0y v\u1eabn c\xf2n.','Open the Profile tab, tap your name, then tap "Delete account". The copy on the server is removed, and the data on this phone stays.')
B.aL_=new A.c("qu\xe1n chay","vegetarian restaurants")
B.aLd=new A.c("Ch\xf9a Hang l\xe0 ng\xf4i ch\xf9a n\u1ed5i ti\u1ebfng nh\u1ea5t \u0111\u1ea3o, ph\u1ea7n th\u1edd n\u1eb1m trong hang \u0111\xe1, tr\u01b0\u1edbc m\u1eb7t l\xe0 bi\u1ec3n. Ch\xf9a \u0110\u1ee5c n\u1eb1m l\u01b0ng ch\u1eebng v\xe1ch n\xfai Gi\u1ebfng Ti\u1ec1n, nh\xecn th\u1eb3ng ra bi\u1ec3n.\n\nM\u1eb7c k\xedn \u0111\xe1o v\xe0 gi\u1eef y\xean l\u1eb7ng khi v\xe0o.","Ch\xf9a Hang is the best known, with its shrine inside a cave facing the sea. Ch\xf9a \u0110\u1ee5c sits halfway up the cliff of Gi\u1ebfng Ti\u1ec1n and looks straight out to sea.\n\nDress modestly and keep quiet inside.")
B.aLc=new A.c("Xem nh\xe3n tr\u01b0\u1edbc: t\u1ecfi L\xfd S\u01a1n c\xf3 nh\xe3n hi\u1ec7u t\u1eadp th\u1ec3 (2009) v\xe0 ch\u1ec9 d\u1eabn \u0111\u1ecba l\xfd (2020). Ch\u1ecdn h\xe0ng ghi r\xf5 t\xean, \u0111\u1ecba ch\u1ec9 n\u01a1i b\xe1n v\xe0 c\xf3 m\xe3 tra ngu\u1ed3n g\u1ed1c.\n\nT\u1ecfi L\xfd S\u01a1n c\u1ee7 nh\u1ecf v\u1eeba, v\u1ecf m\u1ecfng v\xe0 tr\u1eafng, cay d\u1ecbu, th\u01a1m nh\u1eb9. Nh\xecn b\u1eb1ng m\u1eaft th\xec kh\xf3 ch\u1eafc ch\u1eafn, n\xean h\u1ecfi ng\u01b0\u1eddi b\xe1n t\u1ecfi tr\u1ed3ng \u1edf \u0111\xe2u.","Check the label first. L\xfd S\u01a1n garlic has a protected trademark (2009) and geographical indication (2020). Choose packs with the name and address of the seller and a code to check the origin.\n\nL\xfd S\u01a1n garlic has small to medium bulbs, thin white skin and a mild taste. It is hard to be sure by looking, so ask where it was grown.")
B.aLk=new A.c("App ch\u01b0a c\xf3 thanh to\xe1n. B\u1ea1n tr\u1ea3 ti\u1ec1n th\u1eb3ng cho c\u01a1 s\u1edf, v\xe0 mua v\xe9 t\xe0u \u1edf ph\xf2ng v\xe9 ho\u1eb7c cangsaky.com.vn.","The app does not take payments yet. Pay the business directly, and buy ferry tickets at the ticket office or on cangsaky.com.vn.")
B.aLm=new A.c("M\xf3n thay \u0111\u1ed5i theo m\xf9a, n\xean g\u1ecdi h\u1ecfi tr\u01b0\u1edbc.","Dishes change with the season, so call first.")
B.aLt=new A.c("Tr\xean \u0111\u1ea3o tr\u1ea3 b\u1eb1ng ti\u1ec1n Vi\u1ec7t. M\xecnh ch\u01b0a c\xf3 \u0111\u1ecba ch\u1ec9 \u0111\u1ed5i ngo\u1ea1i t\u1ec7 n\xe0o \u1edf \u0111\u1ea3o, n\xean \u0111\u1ed5i \u1edf ng\xe2n h\xe0ng trong \u0111\u1ea5t li\u1ec1n tr\u01b0\u1edbc khi ra.","You pay in Vietnamese \u0111\u1ed3ng here. I have no money exchange listed on the island, so change money at a bank on the mainland first. Bring enough cash in small notes.")
B.aLx=new A.c("C\xe1c tri\u1ec1n \u0111\u1ed3i \u1edf L\xfd S\u01a1n c\xf3 ru\u1ed9ng b\u1eadc thang, b\u1edd x\u1ebfp b\u1eb1ng \u0111\xe1 n\xfai l\u1eeda. C\xf3 \u0111o\u1ea1n cao h\u01a1n 1,5 m v\xe0 d\xe0i h\xe0ng tr\u0103m m\xe9t. B\u1edd \u0111\xe1 gi\u1eef \u0111\u1ea5t khi m\u01b0a l\u1edbn v\xe0 ch\u1eafn gi\xf3 cho h\xe0nh, t\u1ecfi.\n\nB\u1ea1n \u0111\u1ee9ng ng\u1eafm t\u1eeb \u0111\u01b0\u1eddng, \u0111\u1eebng tr\xe8o l\xean b\u1edd \u0111\xe1 k\u1ebbo \u0111\xe1 l\u1edf.","The slopes of L\xfd S\u01a1n have terraced fields with walls of stacked volcanic rock. Some are over 1.5 m high and run for hundreds of metres. They hold the soil in heavy rain and shelter the garlic from the wind.\n\nEnjoy them from the road. Do not climb on the walls, the stones are loose.")
B.aLy=new A.c("C\xe1c qu\xe1n h\u1ea3i s\u1ea3n th\u01b0\u1eddng c\xf3 bia. App ch\u01b0a c\xf3 gi\xe1, b\u1ea1n xem b\u1ea3ng gi\xe1 \u1edf qu\xe1n.\n\n\u0110\xe3 u\u1ed1ng th\xec \u0111\u1eebng ch\u1ea1y xe v\xe0 \u0111\u1eebng xu\u1ed1ng bi\u1ec3n. \u0110\u01b0\u1eddng \u0111\u1ea3o t\u1ed1i v\xe0 h\u1eb9p, nh\u1edd xe \xf4m ch\u1edf v\u1ec1.","Seafood restaurants usually have beer. The app has no prices, so look at the price list.\n\nDo not ride or swim after drinking. The roads are dark and narrow, so take a motorbike taxi back.")
B.v3=new A.c("\u0110\u1ea3o B\xe9","\u0110\u1ea3o B\xe9")
B.aLB=new A.c("B\u1ea1n h\u1ecfi b\xe1c s\u0129 tr\u01b0\u1edbc khi \u0111i, v\xec t\xe0u cao t\u1ed1c l\u1eafc khi c\xf3 s\xf3ng.\n\n\u2022 Ch\u1ecdn ng\xe0y bi\u1ec3n \xeam, ng\u1ed3i gi\u1eefa t\xe0u\n\u2022 B\xe1o nh\xe2n vi\xean tr\xean t\xe0u \u0111\u1ec3 \u0111\u01b0\u1ee3c gi\xfap khi l\xean xu\u1ed1ng\n\u2022 Kh\xf4ng t\u1ef1 u\u1ed1ng thu\u1ed1c ch\u1ed1ng say khi ch\u01b0a h\u1ecfi b\xe1c s\u0129, d\u01b0\u1ee3c s\u0129\n\nM\xecnh ch\u01b0a c\xf3 quy \u0111\u1ecbnh ri\xeang c\u1ee7a t\xe0u cho tr\u01b0\u1eddng h\u1ee3p n\xe0y, b\u1ea1n g\u1ecdi c\u1ea3ng h\u1ecfi th\xeam.","Ask your doctor before you travel, because the speedboat rocks in the waves.\n\n\u2022 Choose a calm day and sit in the middle\n\u2022 Tell the crew so they can help you on and off\n\u2022 Do not take seasickness medicine without asking a doctor or pharmacist\n\nI do not have the boat rules for this case, so call the port to ask.")
B.aLD=new A.c("M\xf9a cua theo b\xe1o VnEconomy, m\u1ed7i n\u0103m c\xf3 th\u1ec3 kh\xe1c.","The season is from VnEconomy and can change each year.")
B.aLG=new A.c("C\xf3 l\u1ea7n. M\u01b0a l\u1edbn t\u1eeb chi\u1ec1u 25 \u0111\u1ebfn s\xe1ng 26/11/2026 l\xe0m nhi\u1ec1u khu tr\xean \u0111\u1ea3o ng\u1eadp, c\xf3 n\u01a1i 0,7 \u0111\u1ebfn 1,5 m, nh\u1ea5t l\xe0 \u1edf An H\u1ea3i. N\u01b0\u1edbc l\xean r\u1ea5t nhanh.\n\nG\u1eb7p m\u01b0a l\u1edbn: \u1edf trong nh\xe0, kh\xf4ng ch\u1ea1y xe qua ch\u1ed7 n\u01b0\u1edbc ch\u1ea3y xi\u1ebft, v\xe0 tr\xe1nh xa v\xe1ch n\xfai.","It has happened. Heavy rain on 25 and 26 November 2026 flooded parts of the island, 0.7 to 1.5 m deep in places, mostly in An H\u1ea3i. The water rose fast.\n\nIn heavy rain, stay inside, do not ride through fast water, and keep away from cliffs.")
B.aLH=new A.c("L\xfd S\u01a1n c\xf2n 24 nh\xe0 c\u1ed5, tu\u1ed5i t\u1eeb 150 \u0111\u1ebfn 200 n\u0103m, khung b\u1eb1ng g\u1ed7.\n\n\u0110\xe2y l\xe0 nh\xe0 ng\u01b0\u1eddi d\xe2n \u0111ang \u1edf. M\xecnh ch\u01b0a bi\u1ebft nh\xe0 n\xe0o m\u1edf c\u1eeda \u0111\xf3n kh\xe1ch, n\xean b\u1ea1n nh\u1edd n\u01a1i \u0111ang \u1edf h\u1ecfi gi\xfap tr\u01b0\u1edbc khi v\xe0o.","L\xfd S\u01a1n still has 24 old wooden houses, 150 to 200 years old.\n\nFamilies live in them. I do not know which ones welcome visitors, so ask the place where you stay to check first.")
B.aLQ=new A.c("C\xf3. L\xfd S\u01a1n n\u1eb1m gi\u1eefa bi\u1ec3n mi\u1ec1n Trung n\xean c\xf3 n\u0103m b\u1ecb b\xe3o, th\u01b0\u1eddng v\xe0o c\xe1c th\xe1ng cu\u1ed1i n\u0103m. Khi c\xf3 tin b\xe3o th\xec t\xe0u ngh\u1ec9 t\u1eeb tr\u01b0\u1edbc.\n\n\u0110\u1eebng ra \u0111\u1ea3o khi \u0111\xe3 c\xf3 tin b\xe3o. N\u1ebfu \u0111ang \u1edf \u0111\u1ea3o, h\xe3y v\u1ec1 s\u1edbm ho\u1eb7c \u1edf l\u1ea1i n\u01a1i ch\u1eafc ch\u1eafn v\xe0 l\xe0m theo h\u01b0\u1edbng d\u1eabn c\u1ee7a \u0111\u1ecba ph\u01b0\u01a1ng.","Yes. L\xfd S\u01a1n is off central Vietnam, so some years bring typhoons, mostly late in the year. Ferries stop before one arrives.\n\nDo not travel here when a typhoon is forecast. If you are already on the island, leave early, or stay in a solid building and follow local instructions.")
B.aLR=new A.c(y.O,"Yes. You need a licence that is valid in Vietnam for that kind of bike, and a helmet.")
B.aLU=new A.c("V\xe0i \u0111i\u1ec1u n\xean tr\xe1nh tr\xean \u0111\u1ea3o:\n\n\u2022 Leo l\xean C\u1ed5ng T\xf2 V\xf2, \u0111\xe3 c\u1ea5m t\u1eeb 15/4/2026\n\u2022 Gi\u1eabm v\xe0o ru\u1ed9ng t\u1ecfi, tr\xe8o l\xean b\u1edd \u0111\xe1\n\u2022 B\u1ebb san h\xf4, x\u1ea3 r\xe1c, x\u1ea3 n\u01b0\u1edbc ng\u1ecdt ph\xed\n\u2022 N\xf3i to, m\u1eb7c h\u1edf trong \u0111\xecnh ch\xf9a\n\u2022 T\u1eafm \u1edf ch\u1ed7 v\u1eafng, \u0111\u1ee9ng s\xe1t m\xe9p \u0111\xe1 khi c\xf3 s\xf3ng\n\u2022 Bay flycam khi ch\u01b0a h\u1ecfi Bi\xean ph\xf2ng","A few things to avoid:\n\n\u2022 Climbing T\xf2 V\xf2 Gate, banned since 15 April 2026\n\u2022 Stepping into garlic fields or climbing on stone walls\n\u2022 Breaking coral, littering or wasting fresh water\n\u2022 Loud voices or revealing clothes in temples\n\u2022 Swimming where nobody else does, or standing at the rock edge in waves\n\u2022 Flying a drone before you ask the border guard")
B.aLV=new A.c("M\u1ed7i n\u01a1i m\u1ed9t gi\u1edd. Nhi\u1ec1u ch\u1ed7 \u1edf Vi\u1ec7t Nam nh\u1eadn ph\xf2ng t\u1eeb 14 gi\u1edd v\xe0 tr\u1ea3 tr\u01b0\u1edbc 12 gi\u1edd, n\xean b\u1ea1n g\u1ecdi h\u1ecfi n\u01a1i m\xecnh \u0111\u1eb7t.\n\nT\u1edbi s\u1edbm ho\u1eb7c v\u1ec1 chuy\u1ebfn chi\u1ec1u th\xec h\u1ecfi g\u1eedi h\xe0nh l\xfd. Nh\xe0 \xedt kh\xe1ch th\u01b0\u1eddng cho nh\u1eadn ph\xf2ng s\u1edbm.","Every place is different. Many stays in Vietnam check in from 2 pm and check out by noon, so call the one you booked.\n\nIf you arrive early or take an afternoon ferry, ask to leave your bags. Small homestays are often flexible.")
B.aM4=new A.c("Ch\u1ec9 v\xe0o m\xf3n kh\xe1ch kh\xe1c \u0111ang \u0103n, ho\u1eb7c d\xf9ng \u1ee9ng d\u1ee5ng d\u1ecbch \u0111\u1ec3 ch\u1ee5p th\u1ef1c \u0111\u01a1n.","Use a translation app to take a photo of the menu, or point at a dish. Ask the price before you order.")
B.aMd=new A.c("N\u0103m 2025, L\xfd S\u01a1n \u0111\xf3n h\u01a1n 171.000 l\u01b0\u1ee3t kh\xe1ch. B\u1ea3y th\xe1ng \u0111\u1ea7u n\u0103m 2026 \u0111\xf3n kho\u1ea3ng 131.000 l\u01b0\u1ee3t.","L\xfd S\u01a1n had over 171,000 visitors in 2025, and about 131,000 in the first seven months of 2026.")
B.aMe=new A.c("\u1ede L\u0103ng Ch\xe1nh, ng\u01b0 d\xe2n l\xe0m l\u1ec5 xu\u1ed1ng ngh\u1ec1 \u0111\u1ea7u m\xf9a bi\u1ec3n v\xe0 l\u1ec5 t\u1ea1 \u01a1n cu\u1ed1i m\xf9a, c\u1ea7u cho chuy\u1ebfn \u0111i b\xecnh an. Ng\xe0y l\u1ec5 do v\u1ea1n ch\xe0i ch\u1ecdn m\u1ed7i n\u0103m.\n\nM\xecnh ch\u01b0a c\xf3 ng\xe0y c\u1ee5 th\u1ec3. Mu\u1ed1n d\u1ef1, b\u1ea1n h\u1ecfi n\u01a1i \u0111ang \u1edf ho\u1eb7c ng\u01b0\u1eddi tr\xf4ng l\u0103ng.","At L\u0103ng Ch\xe1nh, fishermen hold a ceremony when the season opens and another to give thanks when it ends. They choose the days each year.\n\nI do not have the exact dates yet. Ask the place where you stay or the keeper of the temple.")
B.aMg=new A.c("Th\u1ec9nh tho\u1ea3ng th\u1ea5y. S\xe1ng 17/8/2026 c\xf3 \u0111\xe0n c\xe1 heo h\u01a1n 10 con b\u01a1i g\u1ea7n c\u1ea3ng B\u1ebfn \u0110\xecnh, kh\xe1ch tr\xean t\xe0u cao t\u1ed1c nh\xecn th\u1ea5y. Kh\xf4ng c\xf3 tour xem c\xe1 heo, g\u1eb7p \u0111\u01b0\u1ee3c l\xe0 may m\u1eafn.\n\nMu\u1ed1n xem b\u1ed9 x\u01b0\u01a1ng c\xe1 voi th\u1eadt th\xec t\u1edbi L\u0103ng T\xe2n.","Sometimes. On 17 August 2026 more than ten dolphins swam near B\u1ebfn \u0110\xecnh port, and ferry passengers saw them. There is no dolphin tour, it is a matter of luck.\n\nTo see real whale skeletons, visit L\u0103ng T\xe2n.")
B.aMm=new A.c("L\xfd S\u01a1n l\xe0 \u0111\u1ea3o ti\u1ec1n ti\xeau, n\xean \u0111\u1eebng bay khi ch\u01b0a h\u1ecfi. B\u1ea1n g\u1ecdi \u0110\u1ed3n Bi\xean ph\xf2ng 0255 3867 233.","L\xfd S\u01a1n is an outpost island, so do not fly before you ask. Call the border guard at 0255 3867 233.")
B.aMr=new A.c("Kh\xf4ng u\u1ed1ng th\u1eb3ng n\u01b0\u1edbc m\xe1y hay n\u01b0\u1edbc gi\u1ebfng. D\xf9ng n\u01b0\u1edbc \u0111\xf3ng chai ho\u1eb7c n\u01b0\u1edbc \u0111un s\xf4i. Nhi\u1ec1u n\u01a1i \u1edf c\xf3 b\xecnh n\u01b0\u1edbc cho kh\xe1ch, b\u1ea1n h\u1ecfi \u0111\u1ec3 \u0111\u1ee1 d\xf9ng chai nh\u1ef1a.","Do not drink water from the tap or a well. Use bottled or boiled water. Many stays have a water dispenser, so ask and save a plastic bottle.")
B.aMs=new A.c("Bi\u1ec3n \u0111\u1ed9ng th\xec t\xe0u v\xe0 ca n\xf4 ngh\u1ec9. Th\u1ea5y s\xf3ng l\u1edbn th\xec \u0111\u1eebng c\u1ed1 \u0111i.","Ferries and boats stop when the sea is rough. Do not push to go if the waves are big.")
B.aMx=new A.c("tr\xean t\xe0u c\xf3 nh\xe0 v\u1ec7 sinh, Wi-Fi, \u0111\u1ed3 \u0103n hay kh\xf4ng","toilets, Wi-Fi or food on the ferry")
B.aMz=new A.c("Hang C\xf2","Hang C\xf2")
B.aMD=new A.c("Hai \u0111\u1ea3o h\u1ee3p hai ki\u1ec3u \u0111i:\n\n\u2022 \u0110\u1ea3o L\u1edbn: n\xfai l\u1eeda, C\u1ed5ng T\xf2 V\xf2, ch\xf9a, \u0111\xecnh, ru\u1ed9ng t\u1ecfi, nhi\u1ec1u ch\u1ed7 \u0103n \u1edf\n\u2022 \u0110\u1ea3o B\xe9: bi\u1ec3n trong, t\u1eafm v\xe0 l\u1eb7n ng\u1eafm san h\xf4, y\xean t\u0129nh, \xedt d\u1ecbch v\u1ee5\n\nC\xf3 m\u1ed9t ng\xe0y th\xec \u1edf \u0110\u1ea3o L\u1edbn. C\xf3 t\u1eeb hai ng\xe0y v\xe0 bi\u1ec3n \xeam th\xec th\xeam \u0110\u1ea3o B\xe9.","The two islands suit different trips:\n\n\u2022 Main island: volcanoes, T\xf2 V\xf2 Gate, temples, garlic fields, most places to eat and stay\n\u2022 \u0110\u1ea3o B\xe9: clear water, swimming and snorkeling, quiet, few services\n\nWith one day, stay on the main island. With two days or more and a calm sea, add \u0110\u1ea3o B\xe9.")
B.aMH=new A.c("C\u1ea3ng cho t\xe0u ngh\u1ec9 th\xec b\u1ea1n g\u1ecdi ho\u1eb7c t\u1edbi ph\xf2ng v\xe9 h\u1ecfi c\xe1ch tr\u1ea3 v\xe9, \u0111\u1ed5i chuy\u1ebfn. Gi\u1eef v\xe9 v\xe0 gi\u1ea5y t\u1edd \u0111\xe3 d\xf9ng khi mua.\n\nM\xecnh ch\u01b0a c\xf3 quy \u0111\u1ecbnh ho\xe0n ti\u1ec1n ri\xeang cho l\xfac t\xe0u ngh\u1ec9. B\xe1o lu\xf4n cho n\u01a1i \u1edf \u0111\u1ec3 \u0111\u1ed5i ng\xe0y ho\u1eb7c \u1edf th\xeam.","If the port stops the ferries, call or go to the ticket office and ask about a refund or another sailing. Keep the ticket and the ID you used.\n\nI do not have the exact refund rule for that case. Tell your stay as well, so that you can move the date or stay longer.")
B.aMT=new A.c("App gi\xfap b\u1ea1n t\xecm v\xe0 g\u1ecdi th\u1eb3ng cho c\u01a1 s\u1edf, ch\u01b0a gi\u1eef ch\u1ed7 h\u1ed9.\n\n\u2022 M\u1edf m\u1ee5c Ch\u1ed7 \u1edf, \u0102n u\u1ed1ng, Tour ho\u1eb7c Di chuy\u1ec3n, ch\u1ecdn m\u1ed9t n\u01a1i\n\u2022 B\u1ea5m G\u1ecdi \u0111i\u1ec7n ho\u1eb7c Nh\u1eafn Zalo \u0111\u1ec3 h\u1ecfi gi\xe1 v\xe0 gi\u1eef ch\u1ed7","The app helps you find a place and contact it directly. It does not book for you yet.\n\n\u2022 Open Stays, Dining, Tours or Transport and choose a place\n\u2022 Tap Call or Chat on Zalo to ask the price and book")
B.aMZ=new A.c("N\u1eeda ng\xe0y l\xe0 \u0111\u1ee7 \u0111\u1ec3 \u0111i B\xe3i Hang, B\xe3i Sau v\xe0 t\u1eafm bi\u1ec3n tr\xean \u0110\u1ea3o B\xe9. N\xean \u0111i bu\u1ed5i s\xe1ng, s\xf3ng th\u01b0\u1eddng \xeam h\u01a1n. Mu\u1ed1n y\xean t\u0129nh th\xec ng\u1ee7 l\u1ea1i m\u1ed9t \u0111\xeam.","Half a day is enough for B\xe3i Hang, B\xe3i Sau and a swim on \u0110\u1ea3o B\xe9. Go in the morning, when the sea is usually calmer. For peace and quiet, stay one night.")
B.aN0=new A.c("ph\xf2ng ng\u1ee7 t\u1eadp th\u1ec3","dorm beds")
B.Mf=new A.c("t\u1ecfi","garlic")
B.aNj=new A.c("Ch\u1ec9 \u0111\u1ec3 tham kh\u1ea3o. C\u1ea7n ki\u1ec3m tra l\u1ea1i v\u1edbi c\u1ea3ng Sa K\u1ef3.","Only a guide. Please check with Sa K\u1ef3 port.")
B.aNk=new A.c("N\xfai l\u1eeda t\u1ea1o n\xean c\u1ea3 h\xf2n \u0111\u1ea3o, kho\u1ea3ng 1 tri\u1ec7u n\u0103m tr\u01b0\u1edbc. Tr\xean \u0110\u1ea3o L\u1edbn c\xf3 n\u0103m n\xfai l\u1eeda: Th\u1edbi L\u1edbi (169 m, cao nh\u1ea5t), H\xf2n S\u1ecfi, H\xf2n Tai, Gi\u1ebfng Ti\u1ec1n v\xe0 H\xf2n Vung. \u0110\u1ea3o B\xe9 c\xf3 th\xeam ba mi\u1ec7ng n\xfai l\u1eeda.","Volcanoes built the whole island about 1 million years ago. The main island has five: Th\u1edbi L\u1edbi (169 m, the highest), H\xf2n S\u1ecfi, H\xf2n Tai, Gi\u1ebfng Ti\u1ec1n and H\xf2n Vung. \u0110\u1ea3o B\xe9 has three more craters.")
B.aNm=new A.c("B\xe0 con s\u1ed1ng ch\u1ee7 y\u1ebfu b\u1eb1ng ngh\u1ec1 bi\u1ec3n v\xe0 tr\u1ed3ng h\xe0nh, t\u1ecfi. \u1ede L\u0103ng Ch\xe1nh, ng\u01b0 d\xe2n v\u1eabn l\xe0m l\u1ec5 xu\u1ed1ng ngh\u1ec1 \u0111\u1ea7u m\xf9a v\xe0 l\u1ec5 t\u1ea1 \u01a1n cu\u1ed1i m\xf9a.","People on the island mostly fish and grow shallots and garlic. At L\u0103ng Ch\xe1nh, fishermen still hold a ceremony when the season opens and another to give thanks when it ends.")
B.aNo=new A.c("gi\xe1 h\u1ea3i s\u1ea3n theo kg","seafood prices per kilo")
B.aNr=new A.c("T\u1eeb ng\xe0y 1/7/2025, L\xfd S\u01a1n l\xe0 \u0111\u1eb7c khu c\u1ee7a t\u1ec9nh Qu\u1ea3ng Ng\xe3i. Kh\xf4ng c\xf2n huy\u1ec7n L\xfd S\u01a1n. C\xe1c x\xe3 An V\u0129nh, An H\u1ea3i, An B\xecnh \u0111\xe3 gi\u1ea3i th\u1ec3 t\u1eeb n\u0103m 2020.\n\nNg\u01b0\u1eddi d\xe2n v\u1eabn quen g\u1ecdi An V\u0129nh, An H\u1ea3i, \u0110\u1ea3o B\xe9, n\xean h\u1ecfi \u0111\u01b0\u1eddng b\u1eb1ng c\xe1c t\xean n\xe0y l\xe0 \u0111\u01b0\u1ee3c.","Since 1 July 2025 L\xfd S\u01a1n is a special zone of Qu\u1ea3ng Ng\xe3i province. It is no longer a district. The communes An V\u0129nh, An H\u1ea3i and An B\xecnh were dissolved in 2020.\n\nPeople still use those names, so you can use them to ask the way.")
B.aNu=new A.c("Gi\xe1 \u0111\u1ed5i theo ng\xe0y v\xe0 theo m\xf9a. H\xe3y h\u1ecfi gi\xe1 tr\u01b0\u1edbc khi g\u1ecdi m\xf3n, nh\u1ea5t l\xe0 t\xf4m h\xf9m, m\u1ef1c, \u1ed1c b\xe1n theo kg, v\xe0 c\xe2n tr\u01b0\u1edbc m\u1eb7t.","Prices change with the day and season. Ask the price before you order, above all for lobster, squid and sea snails sold by the kilo, and have it weighed in front of you.")
B.aNz=new A.c("M\u1ed9 gi\xf3 l\xe0 ng\xf4i m\u1ed9 kh\xf4ng c\xf3 thi h\xe0i. Khi ng\u01b0\u1eddi l\xednh \u0111i Ho\xe0ng Sa m\u1ea5t ngo\xe0i bi\u1ec3n, gia \u0111\xecnh n\u1eb7n h\xecnh nh\xe2n b\u1eb1ng \u0111\u1ea5t s\xe9t \u0111\u1ec3 g\u1ecdi h\u1ed3n v\u1ec1, r\u1ed3i ch\xf4n thay cho ng\u01b0\u1eddi \u0111\xe3 khu\u1ea5t. \u1ede \xc2m Linh T\u1ef1 c\xf3 m\u1ed9 l\xednh Ho\xe0ng Sa.","A wind tomb is a grave without a body. When a Ho\xe0ng Sa sailor was lost at sea, the family made a clay figure to call the soul home and buried it instead. There are graves of Ho\xe0ng Sa sailors at \xc2m Linh T\u1ef1.")
B.aNM=new A.c("T\u1ecfi v\xe0 \u0111\u1eb7c s\u1ea3n c\xf3 b\xe1n \u1edf ch\u1ee3 An V\u0129nh, g\u1ea7n b\u01b0u \u0111i\u1ec7n, v\xe0 \u1edf nhi\u1ec1u nh\xe0 d\xe2n tr\u1ed3ng t\u1ecfi. App ch\u01b0a c\xf3 c\u1eeda h\xe0ng n\xe0o \u0111\xe3 x\xe1c minh.\n\n\u2022 Ch\u1ecdn h\xe0ng ghi r\xf5 t\xean, \u0111\u1ecba ch\u1ec9 n\u01a1i b\xe1n v\xe0 c\xf3 m\xe3 tra ngu\u1ed3n g\u1ed1c\n\u2022 H\u1ecfi gi\xe1 theo kg v\xe0 c\xe2n tr\u01b0\u1edbc m\u1eb7t","You can buy garlic and local products at the market in An V\u0129nh, near the post office, and from many garlic growers. The app has no verified shop yet.\n\n\u2022 Choose packs with the name and address of the seller and a code to check where it comes from\n\u2022 Ask the price per kilo and have it weighed in front of you")
B.aNP=new A.c("Ph\xed c\xf3 th\u1ec3 thay \u0111\u1ed5i, h\u1ecfi l\u1ea1i khi t\u1edbi n\u01a1i.","Fees can change, so ask when you arrive.")
B.aNY=new A.c("C\u1ea3 \u0111\u1eb7c khu c\xf3 kho\u1ea3ng:\n\n\u2022 120 c\u01a1 s\u1edf l\u01b0u tr\xfa\n\u2022 H\u01a1n 20 nh\xe0 h\xe0ng, qu\xe1n \u0103n\n\u2022 7 t\xe0u cao t\u1ed1c v\xe0 11 ca n\xf4\n\u2022 G\u1ea7n 100 xe ch\u1edf kh\xe1ch\n\nApp m\u1edbi c\xf3 m\u1ed9t ph\u1ea7n trong s\u1ed1 n\xe0y.","The whole island has about:\n\n\u2022 120 places to stay\n\u2022 Over 20 restaurants\n\u2022 7 speedboat ferries and 11 small speedboats\n\u2022 Nearly 100 passenger vehicles\n\nThe app lists only some of them so far.")
B.aO5=new A.c("tour","tour")
B.aOc=new A.c("Gi\xe1 b\xe1n theo kg v\xe0 \u0111\u1ed5i t\u1eebng ng\xe0y. B\u1ea1n h\u1ecfi gi\xe1 tr\u01b0\u1edbc khi g\u1ecdi m\xf3n, v\xe0 c\xe2n tr\u01b0\u1edbc m\u1eb7t.","They are sold by the kilo and change every day. Ask before you order and have it weighed in front of you.")
B.aOh=new A.c("T\xe0u cao t\u1ed1c ch\u1ec9 ghi quy \u0111\u1ecbnh cho kh\xe1ch v\xe0 h\xe0nh l\xfd. B\u1ea1n g\u1ecdi c\u1ea3ng Sa K\u1ef3 0255 3626 431, ho\u1eb7c g\u1eedi xe \u1edf c\u1ea3ng r\u1ed3i thu\xea xe tr\xean \u0111\u1ea3o.","The port only lists rules for passengers and luggage. Call Sa K\u1ef3 port at 0255 3626 431, or park at the port and rent a motorbike on the island.")
B.aOk=new A.c("N\u01a1i b\u1ea1n \u1edf s\u1ebd khai b\xe1o l\u01b0u tr\xfa v\u1edbi c\xf4ng an. B\u1ea1n ch\u1ec9 c\u1ea7n \u0111\u01b0a c\u0103n c\u01b0\u1edbc ho\u1eb7c h\u1ed9 chi\u1ebfu khi nh\u1eadn ph\xf2ng.\n\n\u1ede nh\xe0 ng\u01b0\u1eddi quen th\xec nh\u1edd ch\u1ee7 nh\xe0 khai b\xe1o, ho\u1eb7c h\u1ecfi C\xf4ng an L\xfd S\u01a1n.","The place where you stay reports your stay to the police. You only need to show your passport or ID when you check in.\n\nIf you stay with friends, ask the owner of the house to report it, or ask L\xfd S\u01a1n police.")
B.aOl=new A.c("App ch\u01b0a \u0111\u1ebfm kh\xe1ch \u1edf t\u1eebng n\u01a1i. Mu\u1ed1n v\u1eafng th\xec \u0111i s\u1edbm tr\u01b0\u1edbc 7 gi\u1edd ho\u1eb7c ng\xe0y th\u01b0\u1eddng, v\xe0 ch\u1ecdn n\u01a1i \xedt t\xean tu\u1ed5i h\u01a1n nh\u01b0 Gi\u1ebfng X\xf3 La, khu di t\xedch Su\u1ed1i Ch\xecnh, B\xe3i Sau tr\xean \u0110\u1ea3o B\xe9.\n\nCh\u1ed7 v\u1eafng th\xec \u0111\u1eebng xu\u1ed1ng t\u1eafm m\u1ed9t m\xecnh.","The app does not count visitors. For quiet, go before 7 am or on weekdays, and choose lesser-known places such as X\xf3 La Well, the Su\u1ed1i Ch\xecnh site, or B\xe3i Sau beach on \u0110\u1ea3o B\xe9.\n\nDo not swim alone at an empty beach.")
B.aOp=new A.c("M\xecnh ch\u01b0a c\xf3 \u0111\u1ecba ch\u1ec9 tr\u1ea1m s\u1ea1c xe \u0111i\u1ec7n n\xe0o tr\xean \u0111\u1ea3o. Xe thu\xea th\xec h\u1ecfi ch\u1ee7 xe s\u1ea1c \u1edf \u0111\xe2u, ch\u1ea1y \u0111\u01b0\u1ee3c bao nhi\xeau km m\u1ed9t l\u1ea7n s\u1ea1c.","I do not have a charging station on the island. For a rented electric bike, ask the owner where to charge it and how far it goes.")
B.aOt=new A.c("s\u1ed1 ch\u1ed7 c\u1ee7a t\u1eebng t\xe0u","the number of seats on each ferry")
B.aOL=new A.c("\u0110\u1ea3o thi\u1ebfu n\u01b0\u1edbc ng\u1ecdt, nh\u1ea5t l\xe0 m\xf9a kh\xf4. H\u1ecfi n\u01a1i \u1edf c\xf3 b\u1ed3n ch\u1ee9a kh\xf4ng, v\xe0 t\u1eafm nhanh \u0111\u1ec3 d\xe0nh n\u01b0\u1edbc.","Fresh water is scarce, mostly in the dry season. Ask if your stay has a water tank, and take short showers.")
B.aOM=new A.c("T\u1ecfi L\xfd S\u01a1n c\u1ee7 nh\u1ecf v\u1eeba, v\u1ecf m\u1ecfng tr\u1eafng, cay d\u1ecbu v\xe0 th\u01a1m ri\xeang. C\xf3 \u0111\u01b0\u1ee3c v\u1ecb \u0111\xf3 l\xe0 nh\u1edd \u0111\u1ea5t n\xfai l\u1eeda tr\u1ed9n c\xe1t, kh\xed h\u1eadu bi\u1ec3n v\xe0 c\xe1ch tr\u1ed3ng l\xe2u \u0111\u1eddi c\u1ee7a b\xe0 con.\n\nNh\xe3n hi\u1ec7u t\u1ecfi L\xfd S\u01a1n \u0111\u01b0\u1ee3c b\u1ea3o h\u1ed9 t\u1eeb n\u0103m 2009.","L\xfd S\u01a1n garlic has small to medium bulbs, thin white skin, a mild heat and its own smell. It comes from the volcanic soil and sand, the sea climate, and the way farmers have long grown it.\n\nThe name has been a protected trademark since 2009.")
B.pd=new A.c("S\u1ed1 li\u1ec7u c\u1ee7a UBND \u0111\u1eb7c khu L\xfd S\u01a1n, th\xe1ng 8/2026.","Figures from the L\xfd S\u01a1n authorities, August 2026.")
B.aP3=new A.c("Kh\xf4ng mua, kh\xf4ng l\u1ea5y v\xe0 kh\xf4ng ch\u1ea1m v\xe0o san h\xf4, d\xf9 c\xf2n s\u1ed1ng hay \u0111\xe3 ch\u1ebft. San h\xf4 l\xe0 sinh v\u1eadt s\u1ed1ng, l\u1edbn r\u1ea5t ch\u1eadm, v\xe0 t\u1ef1 l\u1ea5y san h\xf4 c\xf3 th\u1ec3 b\u1ecb ph\u1ea1t.\n\nKhi l\u1eb7n, \u0111\u1eebng \u0111\u1ee9ng l\xean san h\xf4. D\xf9ng kem ch\u1ed1ng n\u1eafng kho\xe1ng ch\u1ea5t ho\u1eb7c m\u1eb7c \xe1o ch\u1ed1ng n\u1eafng.","Do not buy, take or touch coral, living or dead. Coral is alive and grows very slowly, and you can be fined for taking it.\n\nWhen you snorkel, do not stand on it. Use mineral sunscreen or wear a sun shirt.")
B.aPb=new A.c("T\u1ecfi l\xe0 th\u1ef1c ph\u1ea9m v\xe0 gia v\u1ecb, kh\xf4ng thay thu\u1ed1c ch\u1eefa b\u1ec7nh. \u0110ang u\u1ed1ng thu\u1ed1c ho\u1eb7c c\xf3 b\u1ec7nh th\xec h\u1ecfi b\xe1c s\u0129 tr\u01b0\u1edbc khi d\xf9ng nhi\u1ec1u.","Garlic is a food and a spice. It does not replace medicine. If you are ill or take medicine, ask a doctor before eating a lot of it.")
B.aPk=new A.c("T\u1edbi ph\xf2ng v\xe9 ngay, \u0111\u01b0a gi\u1ea5y t\u1edd \u0111\xe3 d\xf9ng khi mua \u0111\u1ec3 nh\xe2n vi\xean t\xecm l\u1ea1i. M\xecnh ch\u01b0a c\xf3 quy \u0111\u1ecbnh c\u1ea5p l\u1ea1i v\xe9, n\xean \u0111i s\u1edbm v\xe0 g\u1ecdi c\u1ea3ng tr\u01b0\u1edbc.","Go to the ticket office at once with the ID you used, so that the staff can look you up. I do not have the rule for a new ticket, so come early and call the port first.")
B.aPl=new A.c("H\xe3y mang h\u1ed9 chi\u1ebfu v\xe0 th\u1ecb th\u1ef1c c\xf2n h\u1ea1n, r\u1ed3i g\u1ecdi h\u1ecfi tr\u01b0\u1edbc \u0110\u1ed3n Bi\xean ph\xf2ng 0255 3867 233 ho\u1eb7c n\u01a1i b\u1ea1n s\u1ebd \u1edf.","Bring your passport and a valid visa, and ask the border guard at 0255 3867 233 or the place where you will stay before you come.")
B.aPt=new A.c("\u0110\xeam tr\u1eddi quang, \xedt tr\u0103ng th\xec \u1edf \u0111\u1ea3o th\u1ea5y sao r\u1ea5t r\xf5. Ch\u1ecdn ch\u1ed7 xa \u0111\xe8n \u0111\u01b0\u1eddng, g\u1ea7n n\u01a1i \u1edf, nh\u01b0 b\u1edd bi\u1ec3n ho\u1eb7c \u0111\u1ed3ng t\u1ecfi.\n\n\u0110\u1eebng ch\u1ea1y l\xean Th\u1edbi L\u1edbi hay ra gh\u1ec1nh \u0111\xe1 ban \u0111\xeam: \u0111\u01b0\u1eddng d\u1ed1c, t\u1ed1i v\xe0 tr\u01a1n. Mang \u0111\xe8n pin v\xe0 \xe1o kho\xe1c.","On a clear night with little moon you can see the stars very well. Pick a dark spot close to where you stay, by the shore or the garlic fields.\n\nDo not ride up Th\u1edbi L\u1edbi or walk on the rocks at night. It is steep, dark and slippery. Bring a torch and a jacket.")
B.aPE=new A.bb("toiden","t\u1ecfi \u0111en|r\u01b0\u1ee3u t\u1ecfi|kem t\u1ecfi|cao t\u1ecfi|t\u1ecfi ng\xe2m|tinh d\u1ea7u t\u1ecfi|n\u01b0\u1edbc \xe9p t\u1ecfi|t\u1ecfi l\xean men","black garlic|garlic wine|garlic cream|garlic ice cream|pickled garlic")
B.aPF=new A.bb("banhit","b\xe1nh \xedt l\xe1 gai|b\xe1nh \xedt","ramie cake|ramie leaf cake|ramie leaf cakes")
B.aFX=new A.c("ch\u1ed7 xem b\xf3ng \u0111\xe1","places to watch football")
B.aPI=new A.bb(B.aFX,"b\xf3ng \u0111\xe1|xem \u0111\xe1 banh|\u0111\xe1 b\xf3ng|\u0111\xe1 banh|s\xe2n b\xf3ng","football|soccer|sports bar")
B.aO_=new A.c("ti\u1ec7m c\u1eaft t\xf3c, l\xe0m \u0111\u1eb9p","hairdressers or beauty salons")
B.aPS=new A.bb(B.aO_,"c\u1eaft t\xf3c|g\u1ed9i \u0111\u1ea7u|l\xe0m t\xf3c|ti\u1ec7m t\xf3c|l\xe0m nail|spa|massage|m\xe1t xa|x\xf4ng h\u01a1i","haircut|hairdresser|barber|spa|massage|salon")
B.aPT=new A.bb("H\u1ed9i d\u1ed3i b\xf2ng An H\u1ea3i","d\u1ed3i b\xf2ng","pomelo game|pomelo")
B.aPW=new A.bb("rongbien","rong bi\u1ec3n","seaweed")
B.aQ0=new A.bb("hanh","h\xe0nh t\xedm|h\xe0nh l\xfd s\u01a1n|c\u1ee7 h\xe0nh","shallot|shallots|purple onion|red onion")
B.aC0=new A.c("ph\xf2ng gym","gyms")
B.aQ2=new A.bb(B.aC0,"ph\xf2ng gym|t\u1eadp gym|gym|ph\xf2ng t\u1eadp|yoga","gym|gyms|fitness|yoga")
B.aDQ=new A.c("ch\u1ed7 h\xe1t karaoke, qu\xe1n bar","karaoke or bars")
B.aQ3=new A.bb(B.aDQ,"karaoke|qu\xe1n bar|bar|pub|v\u0169 tr\u01b0\u1eddng|h\xe1t","karaoke|bar|bars|pub|nightclub|nightlife")
B.aP7=new A.c("r\u1ea1p phim","cinemas")
B.aQd=new A.bb(B.aP7,"r\u1ea1p phim|xem phim|r\u1ea1p chi\u1ebfu","cinema|movie theater|movies")
B.aQg=new A.bb("L\u1ec5 Khao l\u1ec1 th\u1ebf l\xednh Ho\xe0ng Sa","khao l\u1ec1|khao l\u1ec1 th\u1ebf l\xednh|l\u1ec5 khao l\u1ec1","khao le|hoang sa ceremony")
B.aHB=new A.c("h\u1ed3 b\u01a1i c\xf4ng c\u1ed9ng","public swimming pools")
B.aQm=new A.bb(B.aHB,"h\u1ed3 b\u01a1i|b\u1ec3 b\u01a1i","swimming pool|pool")
B.aQv=new A.bb("L\u1ec5 h\u1ed9i \u0111ua thuy\u1ec1n T\u1ee9 linh","\u0111ua thuy\u1ec1n|t\u1ee9 linh","boat race|boat racing|dragon boat")
B.aLn=new A.c("d\u1ecbch v\u1ee5 t\u1ed5 ch\u1ee9c ti\u1ec7c, \u0111\u1ed1t l\u1eeda tr\u1ea1i","party or campfire services")
B.aQA=new A.h7([B.aLn,"\u0111\u1ed1t l\u1eeda tr\u1ea1i|l\u1eeda tr\u1ea1i|team building|teambuilding|ti\u1ec7c n\u01b0\u1edbng|bbq|thu\xea loa|t\u1ed5 ch\u1ee9c sinh nh\u1eadt|c\u1ea7u h\xf4n","campfire|bonfire|bbq|barbecue|party|proposal","/booking?seg=stay"])
B.aNF=new A.c("h\u01b0\u1edbng d\u1eabn vi\xean","tour guides")
B.aQG=new A.h7([B.aNF,"h\u01b0\u1edbng d\u1eabn vi\xean|ng\u01b0\u1eddi d\u1eabn \u0111\u01b0\u1eddng|thu\xea ng\u01b0\u1eddi d\u1eabn|ng\u01b0\u1eddi d\u1eabn \u0111o\xe0n","tour guide|local guide|private guide","/booking?seg=tour"])
B.aDp=new A.c("th\u1ee3 ch\u1ee5p \u1ea3nh v\xe0 ch\u1ed7 thu\xea \xe1o d\xe0i, trang ph\u1ee5c","photographers or costume rental")
B.aQT=new A.h7([B.aDp,"th\u1ee3 ch\u1ee5p|thu\xea th\u1ee3 \u1ea3nh|ch\u1ee5p thu\xea|thu\xea \xe1o d\xe0i|thu\xea trang ph\u1ee5c|thu\xea v\xe1y|ch\u1ee5p \u1ea3nh c\u01b0\u1edbi|quay phim c\u01b0\u1edbi|ch\u1ee5p h\xecnh c\u01b0\u1edbi","photographer|wedding photos|rent a dress","/sights"])
B.aBh=new A.c("b\u1ea3ng gi\u1edd th\u1ee7y tri\u1ec1u","tide times")
B.aQW=new A.h7([B.aBh,"th\u1ee7y tri\u1ec1u|tri\u1ec1u c\u01b0\u1eddng|n\u01b0\u1edbc l\u1edbn|n\u01b0\u1edbc r\xf2ng|gi\u1edd n\u01b0\u1edbc|con n\u01b0\u1edbc","tide|tides|low tide|high tide","/home"])
B.aH7=new A.c("thuy\u1ec1n th\xfang cho kh\xe1ch","basket boat rides")
B.aQZ=new A.h7([B.aH7,"thuy\u1ec1n th\xfang|th\xfang chai|\u0111i th\xfang|ch\xe8o th\xfang","basket boat|coracle","/booking?seg=tour"])
B.aKB=new A.c("D\u1ea5u t\xedch Ho\xe0ng Sa tr\xean \u0111\u1ea3o","Ho\xe0ng Sa sites on the island")
B.aR_=new A.h7(["di t\xedch ho\xe0ng sa|d\u1ea5u t\xedch ho\xe0ng sa|di t\xedch","hoang sa sites|heritage sites|historic sites|historical places",D.fE,B.aKB])
B.aPo=new A.c("\u0110\xecnh, ch\xf9a, l\u0103ng tr\xean \u0111\u1ea3o","Temples and shrines on the island")
B.aR1=new A.h7(["ch\xf9a|\u0111\xecnh|\u0111\u1ec1n|l\u0103ng|mi\u1ebfu|dinh|ch\xf9a chi\u1ec1n|\u0111\xecnh ch\xf9a","temple|temples|pagoda|pagodas|shrine|shrines",D.bH,B.aPo])
B.awB={what:0,where:1,when:2,how:3,which:4,is:5,are:6,the:7,can:8,i:9,much:10,many:11,does:12,from:13,want:14,there:15,please:16,should:17,price:18,ferry:19,boat:20,hotel:21,restaurant:22,weather:23,tomorrow:24,today:25,rent:26,stay:27,night:28,people:29}
B.aSR=new A.ey(B.awB,30,x.M)
B.awG={"b\xecnh minh":0,"m\u1eb7t tr\u1eddi m\u1ecdc":1,sunrise:2,"b\xe3i t\u1eafm":3,"l\u1eb7n bi\u1ec3n":4,diving:5,"kh\u1ea3o c\u1ed5":6,"Dinh B\xe0":7}
B.aSS=new A.ey(B.awG,8,x.M)
B.awk={SOS:0,"c\u1ea5p c\u1ee9u":1,"b\u1ec7nh vi\u1ec7n":2,"tr\u1ea1m y t\u1ebf":3,"c\xf4ng an":4,"kh\u1ea9n c\u1ea5p":5,"s\u1ed1 kh\u1ea9n c\u1ea5p":6,"bi\xean ph\xf2ng":7,"b\xe1c s\u0129":8,sos:9,emergency:10,emergencies:11,"emergency numbers":12,ambulance:13,hospital:14,doctor:15,police:16,"border guard":17,"coast guard":18}
B.aST=new A.ey(B.awk,19,x.M)
B.awP={"112":0,"113":1,"114":2,"115":3}
B.N9=new A.ey(B.awP,4,x.M)
B.aws={the:0,a:1,an:2,is:3,are:4,was:5,were:6,do:7,does:8,did:9,can:10,i:11,you:12,we:13,it:14,they:15,there:16,to:17,of:18,in:19,on:20,at:21,for:22,with:23,and:24,or:25,what:26,where:27,when:28,who:29,why:30,how:31,which:32,any:33,some:34,my:35,me:36,your:37,have:38,has:39,be:40,about:41,tell:42,please:43,much:44,many:45,ly:46,son:47,island:48,this:49,that:50,from:51,get:52,go:53,will:54,should:55,would:56,could:57,if:58,not:59,no:60,so:61,as:62,by:63,up:64,out:65,very:66,good:67,place:68,near:69}
B.Nb=new A.ey(B.aws,70,x.M)
B.aT6=new A.b1([B.cu,B.eX,B.eY,B.fu],x.q)
B.aTl=new A.b1([B.fu,B.bV,B.eX,B.eY,B.lg,B.cu],x.q)
B.aU_=new A.b1([B.qt,B.mm,B.qr,B.qq],A.a5("b1<ib>"))
B.awl={"lyson.quangngai.gov.vn":0,"baovanhoa.vn":1,"vnexpress.net":2}
B.aU0=new A.ey(B.awl,3,x.M)
B.awu={"t\u1ecfi":0,"m\u01b0a":1,"gi\xf3":2,"gi\xe1":3,"qu\xe0":4,"\u0103n":5,"ch\u1ee3":6,"l\u1ec5":7,"h\u1ed9i":8,"t\u1ebft":9,mai:10,"v\u1ec1":11,"ch\xf9a":12,"l\u0103ng":13,"\u0111\u1ec1n":14,"ng\u1ee7":15,"r\u1ebb":16,"\u1ed1c":17,"c\u01a1m":18,"b\xe9":19,"m\u1eb9o":20,"c\u1ee9u":21,"qu\xe1n":22,"ph\xf2ng":23,"b\u01a1i":24,"s\xe9t":25,"\u0111\xf3i":26,"ch\xf3":27,"m\xe8o":28,"c\u0169":29,leo:30,"n\xf3":31,"\u0111\xf3":32}
B.aU1=new A.ey(B.awu,33,x.M)
B.b1A=new A.p(!0,D.x,null,null,null,null,13.5,null,null,null,null,null,1.45,null,null,null,null,null,null,null,null,null,null,null,null,null)
B.b3v=new A.p(!0,D.j,null,null,null,null,15,null,null,null,null,null,1.4,null,null,null,null,null,null,null,null,null,null,null,null,null)
B.wi=new A.p(!0,D.aB,null,null,null,null,14.5,null,null,null,null,null,1.5,null,null,null,null,null,null,null,null,null,null,null,null,null)
B.P3=new C.mF(null,null,null,!1,!1,null,null,null)
B.bdM=new C.Ug(null)})();(function staticFields(){$.bjH=null
$.bqF=null
$.bjG=null
$.biD=null
$.biC=null
$.box=0
$.bwr=null
$.bvg=null
$.boI=null
$.boH=null
$.akL=null
$.bvZ=A.F(x.N,A.a5("L<+length,plain,words(k,L<h>,L<h>)>"))})();(function lazyInitializers(){var w=a.lazyFinal
w($,"c_T","bBJ",()=>A.an(["/chat",new C.bfc()],x.N,A.a5("e(aB)")))
w($,"bZ6","bi7",()=>D.c.kN(C.dU("l\xe0 g\xec c\xf3 kh\xf4ng \u1edf \u0111\xe2u bao nhi\xeau th\u1ebf n\xe0o cho t\xf4i m\xecnh h\u1ecfi \u0111\u01b0\u1ee3c v\xe0 hay v\u1edbi c\u1ee7a c\xe1c nh\u1eefng m\u1ed9t c\xe1i n\xe0y kia \u0111\xf3 th\xec m\xe0 n\xe0o sao v\u1eady \u1ea1 nh\xe9 nha b\u1ea1n em anh ch\u1ecb \u01a1i mu\u1ed1n c\u1ea7n xin bi\u1ebft n\xean h\xf4m nay b\xe2y gi\u1edd khi l\xfac \u0111i \u0111\u1ebfn t\u1edbi ra v\xe0o l\xean tr\xean trong t\u1eeb v\u1ec1 ng\u01b0\u1eddi ta \u0111ang s\u1ebd \u0111\xe3 r\u1ed3i c\xf2n n\u1eefa nh\u1ea5t r\u1ea5t qu\xe1 l\u1eafm l\xfd s\u01a1n \u0111\u1ea3o ch\u1ed7 n\u01a1i \u0111i\u1ec3m gi\xf9m gi\xfap h\u1ea3 \xe0 \u1eeb v\xec t\u1ea1i do nh\u01b0 l\xe0m").b))
w($,"bZ8","bnn",()=>{var v,u=A.aA(x.N)
for(v=$.bi7().gV(0);v.q();)u.H(0,A.fg(v.gE()))
return u})
w($,"c_y","bBE",()=>{var v,u,t,s,r,q,p,o,n,m=null,l=A.a([],x.b)
for(v=A.W(E.Bo,!0,A.a5("fS")),D.c.u(v,E.Bw),u=v.length,t=x.N,s=0;s<v.length;v.length===u||(0,A.z)(v),++s){r=v[s]
q=r.b
p=r.c
o=D.c.fR(p,new C.bef(),t).L(0,"\n")
n=r.gmm()
if(n==null)n="/help"
l.push(C.Ka(q+":\n\n"+o,m,new A.dO(A.j(D.ah.h(0,q))+":\n\n"+D.c.fR(p,new C.beg(),t).L(0,"\n"),B.aiQ,r.f),D.p,"",B.adU,r.e,m,D.p,"",m,B.ax,m,n,m))}return l})
w($,"bZ7","bAU",()=>{var v=x.s,u=A.dv(A.a("tin t\u1ee9c m\u1edbi nh\u1ea5t c\xf3 g\xec kh\xf4ng b\xe1o n\xf3i vi\u1ebft \u0111\u01b0a ch\xed b\xe0i v\u1ec1 \u1edf tr\xean c\u1ee7a v\xe0 l\xe0 \u0111\u01b0\u1ee3c cho th\xec n\xe0o sao th\u1ebf bao gi\u1edd khi h\xf4m nay v\u1eeba r\u1ed3i d\u1ea1o n\xe0y g\u1ea7n \u0111\xe2y l\xfd s\u01a1n \u0111\u1ea3o c\xe1i ch\u01b0a r\u1ed3i \u0111\xe3 \u0111ang s\u1ebd b\u1ecb v\u1edbi nh\u1eefng c\xe1c m\u1ed9t m\xecnh b\u1ea1n t\xf4i em \u01a1i \u1ea1 nh\xe9 \xe0 h\u1ea3 v\u1eady \u0111i ra v\xe0o l\xean xu\u1ed1ng \u0111\xe2u ch\u1ed7 ai m\u1ea5y bao nhi\xeau hay nh\u01b0 \u0111\u1ec3 t\u1eeb n\xe0y kia \u0111\xf3 ng\u01b0\u1eddi mu\u1ed1n bi\u1ebft h\u1ecfi xem \u0111\u1ecdc hot th\u1eddi s\u1ef1 n\xf3ng c\u1eadp nh\u1eadt l\u1ea1i c\xf2n n\u1eefa qu\u1ea3ng ng\xe3i n\u0103m th\xe1ng ng\xe0y gi\u1edd l\xe0m vi\u1ec7c \u0111\u1ebfn t\u1edbi t\u1ea1i theo trong ngo\xe0i c\xf9ng ph\u1ea3i c\u1ea7n n\xean r\u1ea5t qu\xe1 l\u1eafm th\u1eadt s\u1ef1 kh\xe1ch du l\u1ecbch".split(" "),v),x.N)
u.u(0,A.a("from any ve the a an is are of on in to for and what when where who how any news latest new about island ly son there do does did can i you it this that updates headlines today recently quang ngai tell me show".split(" "),v))
return u})
w($,"bZl","bB1",()=>{var v,u,t,s=A.aA(x.N)
for(v="homestay hotel kh\xe1ch s\u1ea1n nh\xe0 h\xe0ng qu\xe1n \u1ed1c c\u01a1m tr\xe0 s\u1eefa sinh t\u1ed1 cho thu\xea xe \u0111i\u1ec7n m\xe1y tham quan \u0111\u1ea3o b\xe9 l\u1edbn l\xfd s\u01a1n tour n\u1eeda c\xe2y x\u0103ng tr\u1ea1m d\u1ea7u ti\u1ec7m hi\u1ec7u qu\u1ea7y thu\u1ed1c t\xe2y c\u1eeda gas station pharmacy drugstore ng\xe0y l\u1eb7n b\xecnh h\u01a1i ng\u1eafm san h\xf4 v\xf2ng quanh c\xe2u c\xe1 ho\xe0ng h\xf4n hostel bungalow ly son ngh\u1ec9 ph\xf2ng c\xf4 ch\u1ecb b\xe0 anh \xf4ng".split(" "),u=v.length,t=0;t<u;++t)s.H(0,v[t])
return s})
w($,"bV1","byD",()=>A.a7("(?<![a-z\xe0-\u1ef9\u0111])(?:\u1edf \u0111\xf3|t\u1edbi \u0111\xf3|\u0111\u1ebfn \u0111\xf3|ra \u0111\xf3|qua \u0111\xf3|sang \u0111\xf3|ch\u1ed7 \u0111\xf3|n\u01a1i \u0111\xf3|b\xean \u0111\xf3|ngo\xe0i \u0111\xf3|over there|there)(?![a-z\xe0-\u1ef9\u0111])",!0,!1,!1))
w($,"bUY","byB",()=>A.a7("over there|(?<!is |are )(?<![a-z])there(?! is| are)(?![a-z])",!0,!1,!1))
w($,"bUZ","byC",()=>A.a7("\\s+(?:v\xe0|va|v\u1edbi l\u1ea1i|v\u1edbi|r\u1ed3i|and|also)\\s+|[,;?]\\s*",!1,!1,!1))
w($,"bV_","bmZ",()=>A.a7("^(?:th\u1ebf c\xf2n|v\u1eady c\xf2n|c\xf2n|th\u1ebf|v\u1eady|and what about|what about|how about|and)\\s+",!0,!1,!1))
w($,"bUX","bmY",()=>A.a7("\\s+(?:th\xec sao|th\xec th\u1ebf n\xe0o|th\u1ebf n\xe0o|sao|th\xec)$",!0,!1,!1))
w($,"bV0","bn_",()=>A.a7("(?<![a-z\xe0-\u1ef9\u0111])(?:\u1edf \u0111\xf3|t\u1edbi \u0111\xf3|\u0111\u1ebfn \u0111\xf3|ra \u0111\xf3|qua \u0111\xf3|sang \u0111\xf3|v\xe0o \u0111\xf3|v\xf4 \u0111\xf3|l\xean \u0111\xf3|xu\u1ed1ng \u0111\xf3|v\u1ec1 \u0111\xf3|ch\u1ed7 \u0111\xf3|n\u01a1i \u0111\xf3|ch\u1ed7 n\xe0y|n\u01a1i n\xe0y|ch\u1ed7 \u1ea5y|n\u01a1i \u1ea5y|\u1edf \u0111\u1ea5y|qu\xe1n \u0111\xf3|ch\xf9a \u0111\xf3|hang \u0111\xf3|n\xf3|over there|there|that place|this place|it)(?![a-z\xe0-\u1ef9\u0111])",!0,!1,!1))
w($,"c09","bBQ",()=>{var v,u,t,s,r,q,p,o,n,m,l=A.a([],x.b)
for(v=x.s,u=x.N,t=0;t<49;++t){s=D.bF[t]
if(D.c.co(B.Cd,new C.bh0(s))){r=s.b
q=A.a([r],v)
p=s.ch
D.c.u(q,p)
o=s.a
n=A.aA(u)
for(r=A.a([r,D.c.gN(s.CW.a.split(" ("))],v),D.c.u(r,p),p=r.length,m=0;m<r.length;r.length===p||(0,A.z)(r),++m)n.H(0,A.fg(r[m]))
l.push(C.Ka("",null,new A.dO("",B.Bh,n.cq(0)),D.p,"",B.Bq,q,B.er,D.p,"",null,B.ax,null,"/sight/"+o,o))}}return l})
w($,"bXN","Wm",()=>{var v=B.oP.gcD()
return"(\\d{1,2}|"+v.L(v,"|")+")"})
w($,"bXQ","bzY",()=>A.a7(" (\\d) ?n ?(\\d) ?d ",!0,!1,!1))
w($,"bXO","bzW",()=>A.a7(" "+$.Wm()+" (?:dem|nights?) ",!0,!1,!1))
w($,"bXL","bzU",()=>A.a7(" "+$.Wm()+" (?:ngay|days?) (?!nua |sau |truoc |ago |later )",!0,!1,!1))
w($,"bXP","bzX",()=>A.a7(" "+$.Wm()+" (?:nguoi lon|nguoi|khach|adults|people|persons|guests|pax|of us) ",!0,!1,!1))
w($,"bXM","bzV",()=>A.a7(" (?:family|group|party) of "+$.Wm()+" ",!0,!1,!1))
w($,"bXK","bzT",()=>A.a7(" "+$.Wm()+" (?:tre em|tre nho|tre|em be|be|dua nho|dua be|kids?|child|children) ",!0,!1,!1))
w($,"bXR","bzZ",()=>A.a7("(?:gia|tien|nhieu|phong|moi|xe|may|dien|price|cost|much|per|a|is) $",!0,!1,!1))
w($,"bZX","Ws",()=>A.a7(" bao nhieu (?:nguoi|km|met|phong|tieng|kg|phut|lau|chuyen|ngay|tuoi|nam|cay|dem|gio|noi|quan|cho|ghe) | how much (?:time|luggage) ",!0,!1,!1))
w($,"bZo","bB2",()=>A.a7("\\s+(?:v\xe0|va|v\u1edbi l\u1ea1i|v\u1edbi|r\u1ed3i|nh\u01b0ng|xong|sau \u0111\xf3|th\xec|and|also|then|but)\\s+|[;?!\\n]+\\s*|,(?!\\d)\\s*|\\.(?=\\s|$)\\s*",!1,!1,!1))
w($,"bZh","bAZ",()=>A.a7(" (?:khong|bao nhieu|tu dau|o dau|dau|may gio|the nao|ra sao|bao lau|bao xa|bang gi|cach nao|kieu gi|gi|(?:\\d+|mot|hai|ba) dem|(?:\\d+|one|two|three) nights?) ",!0,!1,!1))
w($,"c_f","bBA",()=>A.a7("[0-9]+(?:[.,][0-9]+)*[a-z\xe0-\u1ef9\u0111]*|[a-z\xe0-\u1ef9\u0111]+",!0,!1,!1))
w($,"bZ9","bAV",()=>A.a7("^(h\xe0nh (l\xfd|l\xed|tr\xecnh|kh\xe1ch|ch\xednh)|ph\xf2ng (v\xe9|kh\xe1m|ch\u1ed1ng))$",!0,!1,!1))
w($,"bZa","bAW",()=>A.a7("^(kh\u1edfi h\xe0nh|\u0111\u1ed3ng h\xe0nh|bi\xean ph\xf2ng|\u0111\u1ec1 ph\xf2ng|v\u1ecf \u1ed1c|n\u1ea5u \u0103n|stock market)$",!0,!1,!1))})()};
((a,b)=>{a[b]=a.current
a.eventLog.push({p:"main.dart.js_19",e:"endPart",h:b})})($__dart_deferred_initializers__,"zQJKjTLoWqXl2DT/mPmgJyKatxQ=");