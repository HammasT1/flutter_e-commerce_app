# Product Images

Product photos, named `product_1.jpg` to `product_6.jpg` (paths are set in
`lib/features/shop/data/repositories/shop_repository_impl.dart`).

The app shows them edge to edge (cover fit) with rounded corners, so for a
new photo:

- Crop it to a square with the product near the centre.
- Resize it to about 1080 x 1080 px.
- Save it as a JPEG (quality around 85) so it stays under ~150 KB.
