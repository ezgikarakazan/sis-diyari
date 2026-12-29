// The giant at the castle gate, made of rock, moss and fog, and a treasure chest.
static const V ROCK={.50f,.50f,.56f},MOSS={.33f,.52f,.20f},MIST={.72f,.62f,.98f};
S float rough(V p,float f){return .012f*(sinf(p.x*f)*sinf(p.y*f*1.1f+1)*sinf(p.z*f*.9f+2));}
static void limb(V p,H*h,V a,V b,V c,float r1,float r2,float fist){V k=mul(ROCK,.94f+.08f*(sinf(p.y*26+p.x*9)>.2f));float d=sm(cap(p,a,b,r1,r2),cap(p,b,c,r2,r2*1.12f),.05f)+rough(p,17);P(d,k);if(fist>0){float f=sm(len(sub(p,c))-fist,box(sub(p,c),v(0,-.02f,0),v(fist*.92f,fist*.8f,fist*.9f),fist*.5f),.05f)+rough(p,14);P(f,mul(ROCK,1.08f));}}
static void giant(V p,H*h,float a){int m=(int)(a+.5f);float slump=m==3?-.10f:0;V q=v(p.x,p.y-slump,p.z);
 // legs
 for(int i=-1;i<=1;i+=2){float up=m==2&&i>0?.22f:0;V foot=v(.30f*i,.12f+up,.06f+up*.5f);P(sm(ell(p,foot,v(.23f,.15f,.28f)),cap(p,add(foot,v(0,.08f,-.04f)),v(.24f*i,.55f+slump,0),.17f,.20f),.06f)+rough(p,16),mul(ROCK,.88f));for(int t=-1;t<=1;t++)P(len(sub(p,add(foot,v(.10f*t,-.06f,.23f))))-.055f,mul(ROCK,1.15f));}
 // body
 {float d=sm(ell(q,v(0,.98f,0),v(.62f,.56f,.47f)),ell(q,v(0,.68f,.02f),v(.46f,.36f,.40f)),.12f)+rough(q,13)+.5f*rough(q,29);V c=mul(ROCK,.96f+.07f*(sinf(q.y*17+sinf(q.x*7))>0));
  float crack=fabsf(sinf(q.x*6.5f+1.3f*sinf(q.y*7)))*fabsf(q.z>.2f?1:9);if(crack<.09f&&q.y<1.20f&&q.y>.62f){put(h,d,MIST,.3f,.75f);}else{if(q.y>1.22f+.06f*sinf(q.x*14)*sinf(q.z*12))c=mul(MOSS,.9f+.12f*(sinf(q.x*40)*sinf(q.z*40)>0));P(d,c);}}
 // belly plate of lighter stone
 P(ell(q,v(0,.80f,.34f),v(.26f,.22f,.12f))+rough(q,18),mul(ROCK,1.28f));
 // head
 {V H0=v(0,1.50f+(m==3?-.10f:0),.16f);V r=rx(rz(sub(q,H0),m==3?.25f:0),m==3?.25f:-.05f);float d=sm(ell(r,v(0,0,0),v(.33f,.27f,.29f)),box(r,v(0,-.10f,.08f),v(.27f,.12f,.21f),.09f),.08f)+rough(r,17);P(d,mul(ROCK,1.06f));
  P(box(r,v(0,.085f,.235f),v(.27f,.045f,.06f),.03f)+rough(r,20),mul(ROCK,.78f));
  for(int i=-1;i<=1;i+=2){V e=v(.125f*i,-.005f,.262f);if(m==3){P(cap(r,add(e,v(-.05f,-.03f,.02f)),add(e,v(.05f,.03f,.02f)),.014f,.014f),DARK);P(cap(r,add(e,v(-.05f,.03f,.02f)),add(e,v(.05f,-.03f,.02f)),.014f,.014f),DARK);}else{P(len(sub(r,e))-.075f,v(.16f,.14f,.22f));put(h,len(sub(r,add(e,v(-.012f,.0f,.040f))))-.046f,v(.98f,.90f,.55f),.2f,1);P(len(sub(r,add(e,v(-.022f,-.004f,.083f))))-.020f,v(.10f,.08f,.14f));}}
  P(ell(r,v(0,-.075f,.30f),v(.075f,.06f,.07f)),mul(ROCK,1.2f));
  P(cap(r,v(-.12f,-.165f,.27f),v(.12f,m==1||m==2?-.165f:-.155f,.27f),m==1||m==2?.045f:.022f,m==1||m==2?.045f:.022f),v(.14f,.12f,.20f));
  for(int i=-1;i<=1;i+=2){P(box(r,v(.07f*i,-.135f,.295f),v(.022f,.030f,.018f),.008f),WHITE);P(cone(rz(sub(r,v(.24f*i,.17f,0)),-.45f*i),v(0,0,0),.075f,.012f,.24f),mul(ROCK,1.25f));}
  P(sm(ell(r,v(0,.22f,-.02f),v(.27f,.08f,.23f)),ell(r,v(.14f,.17f,.10f),v(.12f,.07f,.12f)),.05f),MOSS);
  for(int i=0;i<4;i++)leaf(r,h,v(.02f,.28f,-.02f),i*1.57f+.4f,.9f,.20f,.04f,i&1?LEAF:GRASS);}
 // a small ruined tower on one shoulder, a mushroom on the other
 {V t=rz(sub(q,v(.46f,1.30f,-.05f)),-.22f);float w=.93f+.07f*(sinf(t.y*60)>.5f);float cr=.045f*(sinf(atan2f(t.z,t.x)*5)>0);P(mx(cyl(t,v(0,.13f,0),.15f,.17f,.01f),-(cyl(t,v(0,.32f,0),.105f,.10f,.01f)))+0*cr,mul(STONE,w));for(int i=0;i<5;i++){float g=i*1.2566f;P(box(ry(sub(t,v(.125f*cosf(g),.325f,.125f*sinf(g))),g),v(0,0,0),v(.03f,.045f,.045f),.008f),mul(STONE,1.05f));}put(h,box(t,v(0,.15f,.145f),v(.028f,.05f,.02f),.015f),GLOW,0,.7f);}
 {V t=rz(sub(q,v(-.47f,1.31f,.06f)),.25f);P(cap(t,v(0,0,0),v(0,.12f,0),.035f,.028f),WHITE);P(mx(ell(t,v(0,.12f,0),v(.11f,.09f,.11f)),-(t.y-.11f)),RED);for(int i=0;i<4;i++)P(len(sub(t,v(.07f*cosf(i*1.6f),.165f,.07f*sinf(i*1.6f))))-.018f,WHITE);}
 // arms by pose
 V sl=v(-.55f,1.12f,.04f),sr=v(.55f,1.12f,.04f);
 if(m==0){limb(q,h,sl,v(-.82f,.80f,.12f),v(-.74f,.42f,.24f),.17f,.135f,.21f);limb(q,h,sr,v(.82f,.80f,.12f),v(.74f,.42f,.24f),.17f,.135f,.21f);}
 else if(m==1){limb(q,h,sl,v(-.86f,1.32f,.10f),v(-.80f,1.78f,.16f),.17f,.135f,.20f);limb(q,h,sr,v(.84f,.84f,.10f),v(.72f,.50f,.26f),.17f,.135f,.21f);V c=v(-.80f,2.08f,.18f);put(h,sm(sm(sm(len(sub(q,add(c,v(0,.16f,0))))-.15f,len(sub(q,c))-.20f,.08f),len(sub(q,add(c,v(.13f,.07f,.05f))))-.13f,.08f),len(sub(q,add(c,v(-.12f,.05f,.02f))))-.14f,.08f),MIST,.4f,.55f);}
 else if(m==2){limb(q,h,sl,v(-.90f,1.36f,.06f),v(-.66f,1.80f,.12f),.17f,.135f,.21f);limb(q,h,sr,v(.90f,1.36f,.06f),v(.66f,1.80f,.12f),.17f,.135f,.21f);}
 else{limb(q,h,sl,v(-.76f,.74f,.12f),v(-.66f,.30f,.26f),.17f,.135f,.21f);limb(q,h,sr,v(.76f,.74f,.12f),v(.66f,.30f,.26f),.17f,.135f,.21f);for(int i=0;i<3;i++){float g=i*2.094f+.5f;star(q,h,v(.34f*cosf(g),1.86f,.16f+.30f*sinf(g)),.16f,-.35f);}}}
static void chest(V p,H*h,float a){V w=mul(v(.62f,.37f,.17f),.9f+.1f*(sinf(p.y*44)>-.6f));V G=AMB;
 P(mx(box(p,v(0,.20f,0),v(.46f,.20f,.30f),.02f),-(a>.5f?box(p,v(0,.36f,0),v(.41f,.16f,.25f),.01f):1e9f)),w);
 for(int i=-1;i<=1;i+=2){P(box(p,v(.36f*i,.20f,0),v(.045f,.21f,.315f),.012f),G);}P(box(p,v(0,.03f,0),v(.475f,.03f,.315f),.012f),G);
 V q=sub(p,v(0,.40f,-.30f));if(a>.5f)q=rx(q,1.15f);q=add(q,v(0,0,-.30f));
 {V k=v(q.x,q.y,q.z);float r=sqrtf(k.y*k.y+k.z*k.z);float d=mx(mx(r-.30f,-k.y),fabsf(k.x)-.46f);if(a>.5f)d=mx(d,-(mx(r-.25f,fabsf(k.x)-.41f)));P(d,mul(v(.66f,.40f,.19f),.9f+.1f*(sinf(atan2f(k.y,k.z)*14)>-.6f)));for(int i=-1;i<=1;i+=2)P(mx(mx(mx(r-.318f,-(r-.24f)),-k.y),fabsf(k.x-.36f*i)-.045f),G);P(mx(mx(mx(r-.315f,-(r-.24f)),fabsf(k.y-.02f)-.035f),fabsf(k.x)-.475f),G);P(box(k,v(0,.0f,.315f),v(.075f,.085f,.025f),.02f),G);if(a<.5f)P(box(k,v(0,-.02f,.34f),v(.018f,.03f,.01f),.006f),DARK);}
 if(a>.5f){for(int i=0;i<22;i++){float t=i*2.4f,r=.075f*sqrtf(i);V c=v(1.05f*r*cosf(t),.36f+.05f*sinf(i*2.1f)+.06f*(1-r*2.2f),.62f*r*sinf(t));V k=rx(rz(sub(p,c),.5f*sinf(i*1.7f)),.4f*cosf(i*2.3f));put(h,cyl(k,v(0,0,0),.075f,.018f,.008f),v(1,.78f,.22f),.8f,.18f);}put(h,sm(cone(p,v(.12f,.40f,.05f),.0f,.07f,.07f),cone(p,v(.12f,.47f,.05f),.07f,.03f,.03f),.005f),v(.30f,.80f,.90f),.9f,.4f);put(h,len(sub(p,v(-.18f,.45f,.08f)))-.055f,RED,.9f,.25f);}}
