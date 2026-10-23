"""Original low-poly assets. Run inside Blender; coordinates here use Godot Y-up."""
import bpy, math, json
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]
colliders=[]
def material(name, color, glow=0):
    m=bpy.data.materials.new(name); m.diffuse_color=(*color,1); m.use_nodes=True
    n=next(n for n in m.node_tree.nodes if n.type=='BSDF_PRINCIPLED')
    n.inputs['Base Color'].default_value=(*color,1)
    n.inputs['Roughness'].default_value=.82
    n.inputs['Emission Color'].default_value=(*color,1); n.inputs['Emission Strength'].default_value=glow
    return m
cream=material('Chalk ceramic',(.62,.7,.67)); dark=material('Deep petrol',(.035,.09,.12))
teal=material('Transit teal',(.05,.36,.36)); orange=material('Rescue orange',(.95,.27,.065))
light=material('Phosphor mint',(.25,1,.75),2); glass=material('Opaque blue canopy',(.035,.19,.28),.3)
def scene(name):
    s=bpy.data.scenes.new(name); bpy.context.window.scene=s; return s
def box(name,p,size,mat,collision=False,bevel=0):
    bpy.ops.mesh.primitive_cube_add(size=1,location=(p[0],-p[2],p[1]))
    o=bpy.context.object; o.name=name; o.scale=(size[0],size[2],size[1]); bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
    o.data.materials.append(mat)
    if bevel:
        mod=o.modifiers.new('Cut corners','BEVEL'); mod.width=bevel; mod.segments=1
        bpy.ops.object.modifier_apply(modifier=mod.name)
    if collision: colliders.append({'position':p,'size':size})
    return o
def export(name):
    # Export only the current authored scene, retaining the user's original scene.
    current=bpy.context.window.scene
    with bpy.context.temp_override(scene=current,view_layer=current.view_layers[0]):
        bpy.ops.export_scene.gltf(filepath=str(ROOT/'assets'/f'{name}.glb'),use_active_scene=True)
carrier=scene('CHRONONAUT - Wayfarer carrier')
box('Hangar deck',(0,-.5,30),(32,1,64),dark,True)
box('Hangar roof',(0,13,30),(34,1,64),cream,True)
for x in [-16,16]:
    box('Hangar wall',(x,6,30),(1,12,64),teal,True)
    box('Armoured service hull',(x*1.5,7,-10),(14,20,138),cream,False,3)
    box('Orange service stripe',(x*1.5,17.1,-10),(5,.3,125),orange)
    for z in range(-65,61,18):
        box('Hull radiator',(x*1.82,8,z),(3,15,5),dark,False,.4)
for z in range(4,61,10):
    for x in [-14.5,14.5]:
        box('Bay rib',(x,6,z),(1,12,.7),cream)
        box('Bay lamp',(x*.94,9,z),(.3,.5,3),light)
    box('Approach dash',(0,.025,z),(.35,.04,3),orange)
for x in [-10,10]: box('Back wall',(x,6,-1),(12,12,1),teal,True)
box('Corridor floor',(0,-.5,-17),(8,1,34),dark,True)
box('Corridor ceiling',(0,5,-17),(8,1,34),cream,True)
for x in [-4,4]:
    box('Corridor wall',(x,2.5,-17),(.5,5,34),teal,True)
    box('Guidance strip',(x*.93,1,-17),(.08,.15,32),light)
for z in [-5,-13,-21,-29]: box('Ceiling light',(0,4.45,z),(3,.1,.5),light)
box('Navigation floor',(0,-.5,-43),(22,1,20),dark,True)
box('Navigation roof',(0,7,-43),(22,1,20),cream,True)
for x in [-11,11]: box('Navigation wall',(x,3,-43),(.5,7,20),teal,True)
box('Observation window',(0,3,-53),(22,7,.4),glass,True)
for x in [-7,7]: box('Nav entry wall',(x,3,-33),(6,7,.5),teal,True)
box('Navigation console',(0,1,-47),(5,2,2),cream,True,.3)
box('Navigation display',(0,2.1,-47),(4,.2,1.5),light)
for x in [-8,8]:
    box('Chart desk',(x,1,-44),(2,2,5),dark,True,.3)
    box('Chart screen',(x,2.1,-44),(1.8,.2,3),orange)
for x,z in [(10,15),(12,13),(-10,22)]: box('Cargo crate',(x,1.2,z),(3,2.4,3),orange,True,.15)
box('Contraband biscuit tin',(12,.4,8),(.8,.8,.8),light)
# Segmented habitat wheel behind the working decks.
for i in range(16):
    a=i*math.tau/16
    o=box('Habitat segment',(36*math.cos(a),36*math.sin(a)+8,-70),(12,7,12),cream,False,1)
    o.rotation_euler[1]=-a
for x in [-24,24]:
    box('Drive housing',(x,7,-88),(12,14,16),dark,False,2)
    box('Drive glow',(x,7,-96.1),(8,9,.3),light)
export('carrier')
(ROOT/'assets'/'collision.json').write_text(json.dumps(colliders))
craft=scene('CHRONONAUT - Minnow scout')
box('Minnow fuselage',(0,0,0),(3,1.6,7),cream,False,.65)
box('Canopy',(0,1,-1),(2,1.2,3.3),glass,False,.4)
for x in [-2.3,2.3]:
    box('Outrigger wing',(x,-.3,1),(3,.35,3),teal,False,.15)
    box('Engine pod',(x*1.4,0,1.5),(1.3,1.5,4),dark,False,.3)
    box('Thruster',(x*1.4,0,3.55),(.8,.8,.1),light)
box('Nose stripe',(0,.81,-2.1),(.5,.03,1.8),orange)
export('scout')
bpy.context.window.scene=carrier
bpy.ops.wm.save_as_mainfile(filepath=str(ROOT/'art'/'chrononaut-ships.blend'))
print('Exported carrier, scout, collisions and editable Blender source.')
