import json,struct,math,pathlib,collections
root=pathlib.Path(r'D:\football-club-2026')
b=(root/'assets/players/adult/athlete.glb').read_bytes(); n=struct.unpack_from('<I',b,12)[0]; j=json.loads(b[20:20+n]); raw=bytearray(b[28+n:]); original=len(raw)
formats={5126:'f',5123:'H',5125:'I',5121:'B'}; sizes={'SCALAR':1,'VEC2':2,'VEC3':3,'VEC4':4,'MAT4':16}
def read(ai):
 a=j['accessors'][ai]; v=j['bufferViews'][a['bufferView']]; fmt='<'+formats[a['componentType']]*sizes[a['type']]; stride=v.get('byteStride',struct.calcsize(fmt)); start=v.get('byteOffset',0)+a.get('byteOffset',0)
 return [struct.unpack_from(fmt,raw,start+i*stride) for i in range(a['count'])]
def add(values,typ,ct):
 while len(raw)%4:raw.append(0)
 start=len(raw); fmt='<'+formats[ct]*sizes[typ]
 for x in values:raw.extend(struct.pack(fmt,*x))
 vi=len(j['bufferViews']); j['bufferViews'].append({'buffer':0,'byteOffset':start,'byteLength':len(raw)-start}); ai=len(j['accessors']); a={'bufferView':vi,'componentType':ct,'count':len(values),'type':typ}
 if typ=='VEC3' and ct==5126:
  a['min']=[min(x[k] for x in values) for k in range(3)]; a['max']=[max(x[k] for x in values) for k in range(3)]
 j['accessors'].append(a); return ai
before=after=0
for mesh in j['meshes']:
 for p in mesh['primitives']:
  attrs={k:read(v) for k,v in p['attributes'].items()}; positions=attrs['POSITION']; groups={}; remap=[]; members=[]
  for i,pos in enumerate(positions):
   grid=.008 if pos[1]>1.55 or abs(pos[0])>.43 else .022
   normal=attrs['NORMAL'][i]; axis=max(range(3),key=lambda k:abs(normal[k])); joints=attrs['JOINTS_0'][i]; weights=attrs['WEIGHTS_0'][i]; dominant=joints[max(range(4),key=lambda k:weights[k])]
   key=tuple(round(v/grid) for v in pos)+(axis,normal[axis]>0,dominant)
   if key not in groups:groups[key]=len(members);members.append([])
   group=groups[key]; members[group].append(i);remap.append(group)
  out={k:[] for k in attrs}
  for ids in members:
   for k in ['POSITION','NORMAL','TEXCOORD_0']:
    x=[sum(attrs[k][i][c] for i in ids)/len(ids) for c in range(len(attrs[k][ids[0]]))]
    if k=='NORMAL':
     length=math.sqrt(sum(v*v for v in x));x=[v/length for v in x] if length>1e-8 else [0.0,1.0,0.0]
    out[k].append(x)
   weight=collections.defaultdict(float)
   for i in ids:
    for joint,w in zip(attrs['JOINTS_0'][i],attrs['WEIGHTS_0'][i]):weight[joint]+=w/len(ids)
   top=sorted(weight.items(),key=lambda x:-x[1])[:4]
   while len(top)<4:top.append((0,0))
   total=sum(w for _,w in top);out['JOINTS_0'].append([a for a,w in top]);out['WEIGHTS_0'].append([w/total for a,w in top])
  ind=read(p['indices']);tri=[];seen=set();before+=len(ind)//3
  for i in range(0,len(ind),3):
   t=tuple(remap[ind[i+k][0]] for k in range(3)); key=tuple(sorted(t))
   if len(set(t))==3 and key not in seen:tri.extend((x,) for x in t);seen.add(key)
  after+=len(tri)//3
  p['attributes']={k:add(v,'VEC2' if k=='TEXCOORD_0' else ('VEC4' if k in ['JOINTS_0','WEIGHTS_0'] else 'VEC3'),5123 if k=='JOINTS_0' else 5126) for k,v in out.items()};p['indices']=add(tri,'SCALAR',5125)
# Every kit surface receives the same original game shader; merge material splits.
for mesh in j['meshes']:
 if len(mesh['primitives'])<2:continue
 combined={k:[] for k in mesh['primitives'][0]['attributes']}; triangles=[]
 for primitive in mesh['primitives']:
  offset=len(combined['POSITION'])
  for k,ai in primitive['attributes'].items():combined[k].extend(read(ai))
  triangles.extend((x[0]+offset,) for x in read(primitive['indices']))
 first=mesh['primitives'][0].copy()
 first['attributes']={k:add(v,'VEC2' if k=='TEXCOORD_0' else ('VEC4' if k in ['JOINTS_0','WEIGHTS_0'] else 'VEC3'),5123 if k=='JOINTS_0' else 5126) for k,v in combined.items()}
 first['indices']=add(triangles,'SCALAR',5125)
 mesh['primitives']=[first]
j['buffers'][0]['byteLength']=len(raw)
# Compact away unused high-detail attribute buffers while retaining skeleton bind matrices.
used={v for m in j['meshes'] for p in m['primitives'] for v in list(p['attributes'].values())+[p['indices']]}
used.update(s['inverseBindMatrices'] for s in j.get('skins',[]))
# Original file contains no animation tracks; retain any future ones as well.
for anim in j.get('animations',[]):
 for s in anim['samplers']:used.update([s['input'],s['output']])
newraw=bytearray(); views=[]; newaccess=[]; mapping={}
for ai in sorted(used):
 a=j['accessors'][ai].copy();old=j['bufferViews'][a['bufferView']];start=old.get('byteOffset',0)
 while len(newraw)%4:newraw.append(0)
 v=old.copy();v['byteOffset']=len(newraw);newraw.extend(raw[start:start+old['byteLength']]);a['bufferView']=len(views);views.append(v);mapping[ai]=len(newaccess);newaccess.append(a)
for m in j['meshes']:
 for p in m['primitives']:p['attributes']={k:mapping[v] for k,v in p['attributes'].items()};p['indices']=mapping[p['indices']]
for s in j.get('skins',[]):s['inverseBindMatrices']=mapping[s['inverseBindMatrices']]
for anim in j.get('animations',[]):
 for s in anim['samplers']:s['input']=mapping[s['input']];s['output']=mapping[s['output']]
j['accessors']=newaccess;j['bufferViews']=views;j['buffers'][0]['byteLength']=len(newraw)
js=json.dumps(j,separators=(',',':')).encode();js+=b' '*((-len(js))%4);newraw+=b'\0'*((-len(newraw))%4)
out=struct.pack('<III',0x46546c67,2,28+len(js)+len(newraw))+struct.pack('<II',len(js),0x4e4f534a)+js+struct.pack('<II',len(newraw),0x004e4942)+newraw
(root/'assets/players/adult/athlete-mobile.glb').write_bytes(out)
print('Triangles',before,'->',after,'bytes',len(b),'->',len(out))
