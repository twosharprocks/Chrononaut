"""Second art pass; run after build_ships.py in the live Blender session."""
import bpy, math, json
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
s=bpy.data.scenes['CHRONONAUT - Wayfarer carrier']
def mesh(name, vertices, faces, material):
    data=bpy.data.meshes.new(name)
    data.from_pydata([(x,-z,y) for x,y,z in vertices],[],faces)
    data.materials.append(bpy.data.materials[material])
    obj=bpy.data.objects.new(name,data); s.collection.objects.link(obj)
    return obj
def box(name,p,d,mat):
    v=[(p[0]+x*d[0]/2,p[1]+y*d[1]/2,p[2]+z*d[2]/2) for x,y,z in [(-1,-1,-1),(1,-1,-1),(1,1,-1),(-1,1,-1),(-1,-1,1),(1,-1,1),(1,1,1),(-1,1,1)]]
    return mesh(name,v,[(0,3,2,1),(4,5,6,7),(0,1,5,4),(3,7,6,2),(0,4,7,3),(1,2,6,5)],mat)
vertices=[]
for i in range(32):
    a=i*math.tau/32
    for r,z in [(32,-74),(34,-74),(32,-66),(34,-66)]:
        vertices.append((r*math.cos(a),8+r*math.sin(a),z))
faces=[]
for i in range(32):
    a=i*4; b=((i+1)%32)*4
    faces += [(a,b,b+1,a+1),(a+2,a+3,b+3,b+2),(a,a+2,b+2,b),(a+1,b+1,b+3,a+3)]
mesh('Continuous habitat truss',vertices,faces,'Deep petrol')
box('Habitat crossbeam',(0,8,-70),(66,3,5),'Transit teal')
box('Habitat vertical spar',(0,8,-70),(3,66,5),'Transit teal')
for x in [-6,6]: box('Berth boundary',(x,.025,30),(.12,.05,42),'Phosphor mint')
for z in [8,48]: box('Berth end',(0,.025,z),(12,.05,.12),'Rescue orange')
for z in range(0,62,4):
    box('Deck joint',(0,.018,z),(31,.02,.035),'Chalk ceramic')
for x in [-10,10]:
    box('Deck joint',(x,.018,30),(.035,.02,62),'Chalk ceramic')
for z in range(-31,0,4):
    box('Corridor panel seam',(0,.015,z),(7.5,.02,.04),'Transit teal')
for obj in s.objects:
    if obj.name=='Navigation console':
        obj.scale.z=.5; obj.location.z=.5
    if obj.name=='Navigation display': obj.location.z=1.1
colliders=json.loads((ROOT/'assets/collision.json').read_text())
for c in colliders:
    if c['position']==[0,1,-47]: c['position']=[0,.5,-47]; c['size']=[5,1,2]
for x in [-24,24]: colliders.append({'position':[x,7,-10],'size':[14,20,138]})
(ROOT/'assets/collision.json').write_text(json.dumps(colliders))
with bpy.context.temp_override(scene=s,view_layer=s.view_layers[0]):
    bpy.ops.export_scene.gltf(filepath=str(ROOT/'assets/carrier.glb'),use_active_scene=True)
bpy.ops.wm.save_as_mainfile(filepath=str(ROOT/'art/chrononaut-ships.blend'))
print('Detail pass complete')
