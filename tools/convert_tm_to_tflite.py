# -*- coding: utf-8 -*-
"""แปลงโมเดล Teachable Machine (TF.js Layers) เป็น TFLite แบบ float32

ใช้ใน virtualenv ที่มี tensorflow==2.15.1 (Keras 2):
  python tools/convert_tm_to_tflite.py <โฟลเดอร์ export ของ TM> assets/models/traffic_light.tflite
แล้วคัดลอก metadata.json ไปเป็น assets/models/traffic_light_metadata.json
ตรวจผลกับต้นฉบับด้วย test/traffic_light_model_test.dart (ค่าอ้างอิงจาก TF.js)
"""
import json
import sys
from pathlib import Path

import numpy as np
import tensorflow as tf


def load_tfjs_layers(model_dir: Path) -> tf.keras.Model:
    spec = json.loads((model_dir / "model.json").read_text(encoding="utf-8"))
    topology = spec["modelTopology"]
    model = tf.keras.models.model_from_json(json.dumps(topology))

    # อ่านน้ำหนักตามลำดับใน manifest (ชื่อ "<layer>/<weight>")
    weights = {}
    for group in spec["weightsManifest"]:
        buf = b"".join((model_dir / p).read_bytes() for p in group["paths"])
        offset = 0
        for w in group["weights"]:
            assert w["dtype"] == "float32", w
            assert "quantization" not in w, w
            n = int(np.prod(w["shape"])) if w["shape"] else 1
            arr = np.frombuffer(buf, dtype="<f4", count=n, offset=offset)
            weights[w["name"]] = arr.reshape(w["shape"])
            offset += n * 4
        assert offset == len(buf), (offset, len(buf))

    used = set()

    def assign(layer):
        if isinstance(layer, tf.keras.Model):
            for sub in layer.layers:
                assign(sub)
            return
        for var in layer.weights:
            short = var.name.split("/")[-1].split(":")[0]
            key = f"{layer.name}/{short}"
            assert key in weights, f"missing {key}"
            assert tuple(var.shape) == weights[key].shape, key
            var.assign(weights[key])
            used.add(key)

    assign(model)
    unused = set(weights) - used
    assert not unused, f"unused weights: {sorted(unused)[:5]}"
    print(f"assigned {len(used)} tensors")
    return model


def main():
    model_dir = Path(sys.argv[1])
    out = Path(sys.argv[2])
    model = load_tfjs_layers(model_dir)
    model.summary(print_fn=lambda s: None)
    print("input", model.input_shape, "output", model.output_shape)

    # ห่อด้วย concrete function ที่รับ [1,224,224,3] คงที่
    @tf.function(input_signature=[tf.TensorSpec([1, 224, 224, 3], tf.float32)])
    def serve(x):
        return model(x, training=False)

    conv = tf.lite.TFLiteConverter.from_concrete_functions(
        [serve.get_concrete_function()], model
    )
    tflite = conv.convert()
    out.write_bytes(tflite)
    model.save(str(out.with_suffix(".keras.h5")))
    print("wrote", out, len(tflite), "bytes")


if __name__ == "__main__":
    main()
