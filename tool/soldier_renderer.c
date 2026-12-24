#include <math.h>
#include <stdlib.h>
typedef struct{float x,y,z;}V;
static V v(float x,float y,float z){V r={x,y,z};return r;}
static V add(V a,V b){return v(a.x+b.x,a.y+b.y,a.z+b.z);} static V sub(V a,V b){return v(a.x-b.x,a.y-b.y,a.z-b.z);} static V mul(V a,float s){return v(a.x*s,a.y*s,a.z*s);}
static float dot(V a,V b){return a.x*b.x+a.y*b.y+a.z*b.z;} static float len(V a){return sqrtf(dot(a,a));} static V nrm(V a){return mul(a,1/(len(a)+1e-9f));}
static V crs(V a,V b){return v(a.y*b.z-a.z*b.y,a.z*b.x-a.x*b.z,a.x*b.y-a.y*b.x);}
static float cl(float x,float a,float b){return x<a?a:x>b?b:x;}
static float sm(float a,float b,float k){float h=cl(.5f+.5f*(b-a)/k,0,1);return b+(a-b)*h-k*h*(1-h);}
static float cap(V p,V a,V b,float r1,float r2){V pa=sub(p,a),ba=sub(b,a);float h=cl(dot(pa,ba)/dot(ba,ba),0,1);return len(sub(pa,mul(ba,h)))-(r1+(r2-r1)*h);}
static float ell(V p,V c,V r){V q=sub(p,c);V a=v(q.x/r.x,q.y/r.y,q.z/r.z);float k0=len(a);V b=v(a.x/r.x,a.y/r.y,a.z/r.z);float k1=len(b);return k0*(k0-1)/(k1+1e-6f);}
static float box(V p,V c,V b,float r){V q=v(fabsf(p.x-c.x)-b.x+r,fabsf(p.y-c.y)-b.y+r,fabsf(p.z-c.z)-b.z+r);V m=v(fmaxf(q.x,0),fmaxf(q.y,0),fmaxf(q.z,0));return len(m)+fminf(fmaxf(q.x,fmaxf(q.y,q.z)),0)-r;}
typedef struct{int type;V hip,chest,head,fL,fR,kL,kR,hL,hR,eL,eR,sL,sR,tipA,tipB,scarf,scarf2;V fwd,side;float blink,flap;}Pose;
static V ik(V a,V c,float l,V hint){V d=sub(c,a);float D=len(d);if(D>2*l*.999f){return mul(add(a,c),.5f);}float h=sqrtf(l*l-D*D/4);V n=nrm(d);V u=nrm(sub(hint,mul(n,dot(hint,n))));return add(mul(add(a,c),.5f),mul(u,h));}
enum{SKIN,HAIR,CLOTH,TRIM,PANTS,BOOT,METAL,WOOD,AMBER,GLOW,EYE,SCARF,CREAM};
static void hit(float d,int m,float*D,int*M){if(d<*D){*D=d;*M=m;}}
static float map(V p,const Pose*s,int*M){float D=1e9;int m=0;int T=s->type;
 // legs
 hit(cap(p,add(s->hip,mul(s->side,.085f)),s->kL,.085f,.07f),PANTS,&D,&m);hit(cap(p,s->kL,s->fL,.07f,.06f),PANTS,&D,&m);
 hit(cap(p,add(s->hip,mul(s->side,-.085f)),s->kR,.085f,.07f),PANTS,&D,&m);hit(cap(p,s->kR,s->fR,.07f,.06f),PANTS,&D,&m);
 V fd=mul(s->fwd,.09f);
 hit(cap(p,add(s->fL,v(0,.01f,0)),add(s->fL,fd),.075f,.07f),BOOT,&D,&m);hit(cap(p,add(s->fR,v(0,.01f,0)),add(s->fR,fd),.075f,.07f),BOOT,&D,&m);
 // body
 V low=add(s->hip,v(0,-.04f,0)); float b=sm(cap(p,low,s->chest,.20f,.155f),ell(p,low,v(.225f,.12f,.21f)),.06f);
 hit(b,CLOTH,&D,&m);
 V mid=add(mul(s->hip,.62f),mul(s->chest,.38f)); hit(ell(p,mid,v(.215f,.035f,.205f)),TRIM,&D,&m);
 // arms
 hit(cap(p,s->sL,s->eL,.072f,.062f),CLOTH,&D,&m);hit(cap(p,s->eL,s->hL,.062f,.052f),CREAM,&D,&m);hit(len(sub(p,s->hL))-.066f,SKIN,&D,&m);
 hit(cap(p,s->sR,s->eR,.072f,.062f),CLOTH,&D,&m);hit(cap(p,s->eR,s->hR,.062f,.052f),CREAM,&D,&m);hit(len(sub(p,s->hR))-.066f,SKIN,&D,&m);
 // scarf
 V nk=add(mul(s->chest,.45f),mul(s->head,.55f)); nk=add(s->chest,mul(sub(s->head,s->chest),.36f));
 hit(ell(p,nk,v(.165f,.07f,.16f)),SCARF,&D,&m); hit(cap(p,add(nk,mul(s->fwd,-.13f)),s->scarf,.05f,.045f),SCARF,&D,&m);hit(cap(p,s->scarf,s->scarf2,.045f,.03f),SCARF,&D,&m);
 // head
 V h=s->head; float hd=ell(p,h,v(.235f,.225f,.225f)); hit(hd,SKIN,&D,&m);
 hit(len(sub(p,add(h,add(mul(s->fwd,.235f),v(0,-.035f,0)))))-.034f,SKIN,&D,&m);
 for(int k=-1;k<=1;k+=2){V e=add(h,add(mul(s->fwd,.196f),add(mul(s->side,.088f*k),v(0,.022f,0))));hit(ell(p,e,v(.034f,.045f*s->blink,.034f)),EYE,&D,&m);
  V er=add(h,add(mul(s->side,.225f*k),v(0,-.01f,0)));hit(len(sub(p,er))-.045f,SKIN,&D,&m);}
 V bk=mul(s->fwd,-.045f);
 if(T==0){ // pointed hood
  float c=fmaxf(ell(p,add(h,add(bk,v(0,.05f,0))),v(.262f,.245f,.255f)),-(p.y-(h.y+.055f+.35f*dot(sub(p,h),s->fwd)))); c=sm(c,cap(p,add(h,add(bk,v(0,.24f,0))),add(h,add(mul(s->fwd,-.24f),v(0,.33f+s->flap*.03f,0))),.10f,.03f),.09f); hit(c,TRIM,&D,&m);
  hit(ell(p,add(h,add(bk,v(0,.0f,0))),v(.245f,.22f,.243f)),HAIR,&D,&m);
 }else if(T==1){ // helmet
  float c=fmaxf(ell(p,add(h,v(0,.045f,0)),v(.265f,.255f,.262f)),-(p.y-(h.y+.075f))); hit(c,METAL,&D,&m); V q=sub(p,add(h,v(0,.085f,0)));float R=sqrtf(q.x*q.x+q.z*q.z);float t=sqrtf((R-.255f)*(R-.255f)+q.y*q.y)-.028f;hit(t,AMBER,&D,&m);hit(len(sub(p,add(h,v(0,.31f,0))))-.045f,AMBER,&D,&m);
  hit(ell(p,add(h,add(bk,v(0,-.0f,0))),v(.243f,.22f,.241f)),HAIR,&D,&m);
 }else if(T==2){ // braid
  float c=fmaxf(ell(p,add(h,add(bk,v(0,.035f,0))),v(.265f,.25f,.262f)),-(p.y-(h.y+.02f+.62f*dot(sub(p,h),s->fwd))));hit(c,HAIR,&D,&m);
  V a=add(h,add(mul(s->fwd,-.2f),v(0,-.02f,0)));for(int i=0;i<4;i++){V q=add(a,add(mul(s->fwd,-.05f*i-.03f*i*fabsf(s->flap)),v(0,-.085f*i+.05f*i*s->flap,0)));hit(len(sub(p,q))-(.068f-.008f*i),i==3?SCARF:HAIR,&D,&m);}
 }else{ // headband
  float c=fmaxf(ell(p,add(h,add(bk,v(0,.045f,0))),v(.262f,.245f,.258f)),-(p.y-(h.y+.045f+.50f*dot(sub(p,h),s->fwd))));
  for(int i=0;i<5;i++){float a=-1.f+i*.5f;V q=add(h,add(mul(s->fwd,-.02f+.10f*cosf(a*2)),add(mul(s->side,.17f*sinf(a)),v(0,.235f,0))));c=sm(c,len(sub(p,q))-.075f,.05f);}
  hit(c,HAIR,&D,&m);V q=sub(p,add(h,v(0,.075f,0)));q.y-=.12f*dot(q,s->fwd);float R=sqrtf(q.x*q.x+q.z*q.z);hit(fmaxf(R-.262f,fabsf(q.y)-.03f)*.9f,SCARF,&D,&m);
  V t=add(h,add(mul(s->fwd,-.25f),v(0,.04f,0)));hit(cap(p,t,add(t,add(mul(s->fwd,-.13f),v(0,-.06f+.05f*s->flap,.03f))),.035f,.022f),SCARF,&D,&m);
 }
 // held item
 V A=s->tipA,B=s->tipB; V ax=nrm(sub(B,A));
 if(T==1){ V c=add(s->hL,mul(s->fwd,.05f));V n=nrm(add(s->fwd,mul(s->side,.55f)));V q=sub(p,c);float y=dot(q,n);float R=sqrtf(fmaxf(dot(q,q)-y*y,0));
  float d=fmaxf(R-.27f,fabsf(y+R*R*.7f)-.03f)*.85f;hit(d,WOOD,&D,&m);float rr=sqrtf((R-.27f)*(R-.27f)+(y+.05f)*(y+.05f))-.028f;hit(rr,METAL,&D,&m);hit(len(sub(p,add(c,mul(n,.0f))))-.085f,GLOW,&D,&m);
  hit(cap(p,A,B,.022f,.022f),WOOD,&D,&m);hit(len(sub(p,B))-.085f,GLOW,&D,&m);V b2=sub(B,mul(ax,.09f));hit(len(sub(p,b2))-.05f,METAL,&D,&m);
 }else{ hit(cap(p,A,B,.024f,.022f),WOOD,&D,&m);
  if(T==3){ V t=sub(B,mul(ax,.05f));V o=nrm(sub(s->fwd,mul(ax,dot(s->fwd,ax))));V q=sub(p,t);float a=-dot(q,ax),bb=-dot(q,o),c=dot(q,nrm(crs(ax,o)))+.035f*sinf(bb*13+s->flap*3)*cl(bb*3,0,1);
    float dx=fmaxf(-a,a-.36f+.10f*bb),dy=fmaxf(-bb,bb-.52f);float d=fmaxf(fmaxf(dx,dy),fabsf(c)-.012f)*.7f;hit(d,AMBER,&D,&m);hit(len(sub(p,B))-.045f,METAL,&D,&m);
  }else{ V L=add(B,v(0,-.0f,0));hit(box(p,add(L,v(0,.0f,0)),v(.062f,.075f,.062f),.02f),GLOW,&D,&m);hit(box(p,add(L,v(0,.10f,0)),v(.078f,.02f,.078f),.012f),METAL,&D,&m);hit(box(p,add(L,v(0,-.09f,0)),v(.075f,.018f,.075f),.012f),METAL,&D,&m);
   for(int i=0;i<4;i++){V q=add(L,v((i&1?1:-1)*.064f,0,(i&2?1:-1)*.064f));hit(cap(p,add(q,v(0,-.08f,0)),add(q,v(0,.09f,0)),.011f,.011f),METAL,&D,&m);} }
 }
 *M=m;return D;}
static V col(int m,int T){static const float cl4[4][3]={{.13f,.42f,.44f},{.62f,.25f,.17f},{.25f,.46f,.25f},{.28f,.32f,.56f}};static const float tr[4][3]={{.50f,.27f,.13f},{.35f,.20f,.12f},{.80f,.50f,.16f},{.62f,.22f,.18f}};static const float hr[4][3]={{.16f,.09f,.05f},{.30f,.17f,.08f},{.42f,.18f,.07f},{.10f,.08f,.08f}};static const float sk[4][3]={{.86f,.60f,.43f},{.93f,.70f,.53f},{.95f,.72f,.55f},{.72f,.47f,.32f}};
 switch(m){case SKIN:return v(sk[T][0],sk[T][1],sk[T][2]);case HAIR:return v(hr[T][0],hr[T][1],hr[T][2]);case CLOTH:return v(cl4[T][0],cl4[T][1],cl4[T][2]);case TRIM:return v(tr[T][0],tr[T][1],tr[T][2]);case PANTS:return v(.30f,.24f,.19f);case BOOT:return v(.20f,.12f,.08f);case METAL:return v(.50f,.53f,.55f);case WOOD:return v(.45f,.28f,.14f);case AMBER:return v(.95f,.62f,.16f);case GLOW:return v(1.f,.80f,.36f);case EYE:return v(.04f,.03f,.03f);case SCARF:return v(.95f,.62f,.17f);default:return v(.86f,.78f,.62f);}}
static void pose(Pose*s,int T,int an,float f){float ph=f*6.2831853f;s->type=T;s->fwd=v(1,0,0);s->side=v(0,0,1);s->blink=1;float bob=0,lean=0,jump=0;V fL=v(0,0,.10f),fR=v(0,0,-.10f);V hR=v(.20f,.50f,-.20f),hL=v(.10f,.45f,.24f);float tilt=.12f;s->flap=sinf(ph);
 if(an==0){bob=.012f*sinf(ph);fL.x=.03f;fR.x=-.05f;s->blink=(f>.80f&&f<.90f)?.15f:1;tilt=.06f;hR=v(.17f,.50f+bob,-.24f);}
 if(an==1){float a=sinf(ph),b=cosf(ph);fL=v(.30f*a,fmaxf(0,.22f*b),.09f);fR=v(-.30f*a,fmaxf(0,-.22f*b),-.09f);bob=.045f*fabsf(sinf(ph+.6f));lean=.13f;hL=v(.05f-.20f*a,.50f+.05f*b,.24f);hR=v(.20f+.06f*a,.52f+.03f*fabsf(b),-.22f);tilt=.55f;s->flap=sinf(ph*2);}
 if(an==2){float k=f<.3f?-(f/.3f)*.6f:(f<.5f?-.6f+(f-.3f)/.2f*1.6f:1-(f-.5f)/.5f);lean=.05f+.16f*k;fL=v(.16f+.12f*fmaxf(k,0),0,.10f);fR=v(-.20f,0,-.10f);bob=-.03f*fabsf(k);hR=v(.18f+.26f*k,.54f+.05f*k,-.20f);hL=v(.16f+.10f*k,.50f,.22f);tilt=1.15f;s->flap=k;}
 if(an==3){float u=fmaxf(0,sinf(ph));jump=.26f*u;fL=v(.05f,.10f*u,.12f);fR=v(-.10f,.16f*u,-.12f);hR=v(.12f,.86f+.12f*u,-.26f);hL=v(.02f,.84f+.12f*u,.30f);tilt=.05f;bob=.02f*u-.03f*(1-u);s->flap=sinf(ph);}
 if(T==1&&an<3){hL.x+=.14f;hL.y+=.02f;hL.z=.20f;}
 V J=v(0,jump,0);s->hip=add(v(0,.40f+bob,0),J);s->chest=add(s->hip,v(.02f+lean,.27f,0));s->head=add(s->chest,v(.02f+lean*.55f,.29f,0));s->fL=add(add(fL,v(0,.07f,0)),J);s->fR=add(add(fR,v(0,.07f,0)),J);
 s->kL=ik(add(s->hip,v(0,0,.085f)),s->fL,.185f,v(1,.2f,0));s->kR=ik(add(s->hip,v(0,0,-.085f)),s->fR,.185f,v(1,.2f,0));
 V sh=v(lean,0,0);s->hL=add(add(hL,sh),add(J,v(0,bob,0)));s->hR=add(add(hR,sh),add(J,v(0,bob,0)));s->sL=add(s->chest,v(0,-.02f,.15f));s->sR=add(s->chest,v(0,-.02f,-.15f));s->eL=ik(s->sL,s->hL,.17f,v(-.6f,-.7f,.3f));s->eR=ik(s->sR,s->hR,.17f,v(-.6f,-.7f,-.3f));
 V d=v(sinf(tilt),cosf(tilt),0);float up=T==3?.78f:T==1?.42f:.66f,dn=T==1?.10f:.42f;s->tipB=add(s->hR,mul(d,up));s->tipA=sub(s->hR,mul(d,dn));
 V nk=add(s->chest,v(-.12f,.10f,0));float w=an==1?1.f:.35f;s->scarf=add(nk,v(-.12f-.05f*w,-.10f+.10f*w+.03f*s->flap,.02f));s->scarf2=add(s->scarf,v(-.09f-.07f*w,-.10f+.09f*w-.05f*s->flap,.02f));}
void render(int T,int an,float f,int N,float*out){Pose s;pose(&s,T,an,f);
 float yaw=.92f,pit=.18f;V F=nrm(v(-sinf(yaw)*cosf(pit),-sinf(pit),-cosf(yaw)*cosf(pit)));V R=nrm(crs(F,v(0,1,0)));V U=crs(R,F);V L=nrm(v(.10f,.80f,.65f)),RIM=nrm(v(-.5f,.35f,-.9f));V lamp=(T==3)?add(s.chest,v(.4f,.2f,.3f)):s.tipB;
 #pragma omp parallel for schedule(dynamic,8)
 for(int j=0;j<N;j++)for(int i=0;i<N;i++){float x=((i+.5f)/N-.5f)*2.36f+.12f,y=(.5f-(j+.5f)/N)*2.36f+.98f;V o=add(add(mul(R,x),mul(U,y)),mul(F,-3));float t=1.6f;int m=0,h=0;float mind=1;for(int k=0;k<110;k++){float d=map(add(o,mul(F,t)),&s,&m);if(d<mind)mind=d;if(d<.0012f){h=1;break;}t+=d*.85f;if(t>4.6f)break;}
  float*q=out+(j*N+i)*4;q[0]=q[1]=q[2]=q[3]=0;if(!h)continue;V p=add(o,mul(F,t));int e;float E=.0018f;V n=nrm(v(map(add(p,v(E,0,0)),&s,&e)-map(add(p,v(-E,0,0)),&s,&e),map(add(p,v(0,E,0)),&s,&e)-map(add(p,v(0,-E,0)),&s,&e),map(add(p,v(0,0,E)),&s,&e)-map(add(p,v(0,0,-E)),&s,&e)));
  float sh=1,tt=.03f;for(int k=0;k<22;k++){float d=map(add(p,mul(L,tt)),&s,&e);sh=fminf(sh,9*d/tt);if(sh<.02f)break;tt+=cl(d,.02f,.12f);if(tt>1.4f)break;}sh=cl(sh,0,1);
  float ao=0,w=1;for(int k=1;k<=4;k++){float hh=.045f*k;ao+=(hh-map(add(p,mul(n,hh)),&s,&e))*w;w*=.65f;}ao=cl(1-2.6f*ao,.25f,1);
  V c=col(m,T);float df=cl(dot(n,L),0,1);float wr=cl(dot(n,L)*.5f+.5f,0,1);V hv=nrm(sub(L,F));float sp=powf(cl(dot(n,hv),0,1),m==METAL?40:m==EYE?90:18)*(m==METAL?.9f:m==EYE?1.f:.10f);float fr=powf(1-cl(-dot(n,F),0,1),3);
  V tl=sub(lamp,p);float ld=len(tl);float lg=cl(dot(n,mul(tl,1/ld)),0,1)*.16f/(.08f+ld*ld);
  float grain=.94f+.06f*sinf(p.x*91+p.y*57)*sinf(p.z*83+p.y*31);if(m==WOOD||m==CLOTH)c=mul(c,grain);
  V r;if(m==GLOW){float k=.75f+.45f*cl(-dot(n,F),0,1);r=v(1.05f*k,.86f*k,.46f*k);}else{
   r.x=c.x*((1.12f*df*sh+.26f*wr)+.36f*ao*.92f+lg*1.35f);r.y=c.y*((1.04f*df*sh+.26f*wr)+.37f*ao+lg*.92f);r.z=c.z*((.90f*df*sh+.28f*wr)+.42f*ao+lg*.42f);
   float rm=cl(dot(n,RIM),0,1)*fr*1.1f;r=add(r,v(.30f*rm+sp*sh,.55f*rm+sp*sh,.62f*rm+sp*sh));r=mul(r,.45f+.55f*ao);}
  q[0]=powf(cl(r.x,0,1),.80f);q[1]=powf(cl(r.y,0,1),.80f);q[2]=powf(cl(r.z,0,1),.80f);q[3]=1;}}
