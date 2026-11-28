import os

root = r"D:\Godot\Pratikum\TA\Network-Defender"


def atlas_block(res_id, idx, x, y, w, h):
    return (
        '[sub_resource type="AtlasTexture" id="AtlasTexture_%s_%d"]\n'
        'atlas = ExtResource("%s")\n'
        "region = Rect2(%d, %d, %d, %d)\n"
    ) % (res_id, idx, res_id, x, y, w, h)


def anim_block(name, loop, speed, res_id, count):
    frames = []
    for i in range(count):
        frames.append(
            '{\n"duration": 1.0,\n"texture": SubResource("AtlasTexture_%s_%d")\n}'
            % (res_id, i)
        )
    body = ",\n".join(frames)
    loop_n = 1 if loop else 0
    return (
        '{\n"frames": [%s],\n"loop": %d,\n"name": &"%s",\n"speed": %.1f\n}'
        % (body, loop_n, name, speed)
    )


def write_spriteframes(path, uid, textures, anims, frame_w, frame_h):
    lines = ['[gd_resource type="SpriteFrames" format=3 uid="%s"]' % uid, ""]
    for tid, tuid, tpath in textures:
        lines.append(
            '[ext_resource type="Texture2D" uid="%s" path="%s" id="%s"]'
            % (tuid, tpath, tid)
        )
    lines.append("")
    for _name, _loop, _speed, tid, count in anims:
        for i in range(count):
            lines.append(atlas_block(tid, i, i * frame_w, 0, frame_w, frame_h))
    anim_txt = ",\n".join(
        anim_block(n, loop, speed, tid, count) for n, loop, speed, tid, count in anims
    )
    lines.append("[resource]")
    lines.append("animations = [%s]" % anim_txt)
    lines.append("")
    text = "\n".join(lines)
    with open(path, "w", newline="\n") as handle:
        handle.write(text)
    print("wrote", path, "bytes", len(text))


write_spriteframes(
    os.path.join(root, "resources", "frames_brute_force.tres"),
    "uid://cbf3n7k2m8q1a",
    [
        ("1_atk", "uid://q5vg6dykpd23", "res://assets/musuh/yokai/Karasu_tengu/Attack_1.png"),
        ("2_dead", "uid://dejwvk1cpg2o1", "res://assets/musuh/yokai/Karasu_tengu/Dead.png"),
        ("3_hurt", "uid://clrjsynjfky7i", "res://assets/musuh/yokai/Karasu_tengu/Hurt.png"),
        ("4_idle", "uid://cmoq0fa8i6sms", "res://assets/musuh/yokai/Karasu_tengu/Idle.png"),
        ("5_walk", "uid://df7kex2b4hkuy", "res://assets/musuh/yokai/Karasu_tengu/Walk.png"),
    ],
    [
        ("attack", False, 9.0, "1_atk", 6),
        ("dead", False, 8.0, "2_dead", 6),
        ("hurt", False, 10.0, "3_hurt", 3),
        ("idle", True, 6.0, "4_idle", 6),
        ("walk", True, 10.0, "5_walk", 8),
    ],
    128,
    128,
)

write_spriteframes(
    os.path.join(root, "resources", "frames_sql_injection.tres"),
    "uid://csq8j4w1p6n2b",
    [
        ("1_atk", "uid://dut1o4uh4wg3q", "res://assets/musuh/yokai/Kitsune/Attack_1.png"),
        ("2_dead", "uid://ceg365ercbns", "res://assets/musuh/yokai/Kitsune/Dead.png"),
        ("3_hurt", "uid://bj3801fkiajg0", "res://assets/musuh/yokai/Kitsune/Hurt.png"),
        ("4_idle", "uid://ccvw6ppryuoxe", "res://assets/musuh/yokai/Kitsune/Idle.png"),
        ("5_walk", "uid://dnuxvororkxwc", "res://assets/musuh/yokai/Kitsune/Walk.png"),
    ],
    [
        ("attack", False, 12.0, "1_atk", 10),
        ("dead", False, 10.0, "2_dead", 10),
        ("hurt", False, 10.0, "3_hurt", 2),
        ("idle", True, 8.0, "4_idle", 8),
        ("walk", True, 10.0, "5_walk", 8),
    ],
    128,
    128,
)

write_spriteframes(
    os.path.join(root, "resources", "frames_sql_fire.tres"),
    "uid://cf1r3x9k5t7c2",
    [
        ("1_fire", "uid://bn33o74idr3lt", "res://assets/musuh/yokai/Kitsune/Fire_1.png"),
    ],
    [
        ("fire", False, 18.0, "1_fire", 14),
    ],
    64,
    64,
)
