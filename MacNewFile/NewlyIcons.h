#import <Cocoa/Cocoa.h>

// FinderSync menus may transport images without honoring the template flag.
// Resolve the system foreground when each menu is built and send a colored image.
static inline NSColor *NewlyMenuForeground(void) {
    NSString *style = [[NSUserDefaults standardUserDefaults] stringForKey:@"AppleInterfaceStyle"];
    return [style isEqualToString:@"Dark"] ? [NSColor colorWithWhite:0.88 alpha:1] : [NSColor colorWithWhite:0.16 alpha:1];
}

// A single document silhouette, stroke and type scale for all five file types.
static inline NSImage *NewlyDocumentIcon(NSString *letter) {
    NSImage *image = [NSImage imageWithSize:NSMakeSize(16, 16) flipped:NO drawingHandler:^BOOL(NSRect rect) {
        [NewlyMenuForeground() setStroke];
        NSBezierPath *outline = [NSBezierPath bezierPath];
        outline.lineWidth = 1.1;
        outline.lineJoinStyle = NSLineJoinStyleRound;
        [outline moveToPoint:NSMakePoint(3, 1.5)];
        [outline lineToPoint:NSMakePoint(13, 1.5)];
        [outline lineToPoint:NSMakePoint(13, 11)];
        [outline lineToPoint:NSMakePoint(9.5, 14.5)];
        [outline lineToPoint:NSMakePoint(3, 14.5)];
        [outline closePath];
        [outline stroke];
        NSBezierPath *fold = [NSBezierPath bezierPath];
        fold.lineWidth = 1.1;
        [fold moveToPoint:NSMakePoint(9.5, 14.5)];
        [fold lineToPoint:NSMakePoint(9.5, 11)];
        [fold lineToPoint:NSMakePoint(13, 11)];
        [fold stroke];
        NSDictionary *attributes = @{
            NSFontAttributeName: [NSFont systemFontOfSize:7 weight:NSFontWeightSemibold],
            NSForegroundColorAttributeName: NewlyMenuForeground()
        };
        NSSize size = [letter sizeWithAttributes:attributes];
        [letter drawAtPoint:NSMakePoint((16-size.width)/2, 3) withAttributes:attributes];
        return YES;
    }];
    image.template = NO;
    return image;
}
static inline NSImage *NewlySystemIcon(NSString *symbol) {
    NSImage *image = [NSImage imageWithSystemSymbolName:symbol accessibilityDescription:nil];
    image = [image imageWithSymbolConfiguration:[NSImageSymbolConfiguration configurationWithPointSize:14 weight:NSFontWeightRegular]];
    NSImage *source = image;
    NSImage *tinted = [NSImage imageWithSize:source.size flipped:NO drawingHandler:^BOOL(NSRect rect) {
        [source drawInRect:rect];
        [NewlyMenuForeground() setFill];
        NSRectFillUsingOperation(rect, NSCompositingOperationSourceIn);
        return YES;
    }];
    tinted.template = NO;
    return tinted;
}

// Render the supplied blue-green glyph as an alpha mask without changing its shape.
// The light app-icon tile is excluded; the document and plus cut-out stay intact.
static inline NSImage *NewlyBrandStatusIcon(void) {
    NSImage *source = [NSImage imageNamed:@"NewlyMenuIcon"];
    CGImageRef cg = [source CGImageForProposedRect:NULL context:nil hints:nil];
    if (!cg) return nil;
    size_t width = CGImageGetWidth(cg), height = CGImageGetHeight(cg);
    NSBitmapImageRep *mask = [[NSBitmapImageRep alloc] initWithBitmapDataPlanes:NULL pixelsWide:width
        pixelsHigh:height bitsPerSample:8 samplesPerPixel:4 hasAlpha:YES isPlanar:NO
        colorSpaceName:NSDeviceRGBColorSpace bytesPerRow:width*4 bitsPerPixel:32];
    CGColorSpaceRef space = CGColorSpaceCreateDeviceRGB();
    CGContextRef context = CGBitmapContextCreate(mask.bitmapData,width,height,8,mask.bytesPerRow,space,
        kCGImageAlphaPremultipliedLast | kCGBitmapByteOrder32Big);
    CGColorSpaceRelease(space);
    if (!context) return nil;
    CGContextDrawImage(context,CGRectMake(0,0,width,height),cg);
    CGContextRelease(context);
    for (size_t y=0;y<height;y++) {
        for (size_t x=0;x<width;x++) {
            unsigned char *pixel = mask.bitmapData + y*mask.bytesPerRow + x*4;
            CGFloat chroma = (MAX(pixel[1],pixel[2])-(CGFloat)pixel[0])/255.0;
            CGFloat alpha = MIN(1,MAX(0,(chroma-0.04)/0.35));
            pixel[0]=pixel[1]=pixel[2]=0;
            pixel[3]=(unsigned char)(alpha*255);
        }
    }
    // Tight, square framing preserves the original aspect ratio while removing tile padding.
    size_t left=width, top=height, right=0, bottom=0;
    for (size_t y=0;y<height;y++) {
        for (size_t x=0;x<width;x++) {
            if (mask.bitmapData[y*mask.bytesPerRow+x*4+3] > 8) {
                left=MIN(left,x); right=MAX(right,x);
                top=MIN(top,y); bottom=MAX(bottom,y);
            }
        }
    }
    if (left>right || top>bottom) return nil;
    CGFloat side=MAX(right-left+1,bottom-top+1)*1.06;
    CGRect bounds=CGRectMake(((CGFloat)left+right+1-side)/2,
                             ((CGFloat)top+bottom+1-side)/2,side,side);
    CGImageRef cropped=CGImageCreateWithImageInRect(mask.CGImage,bounds);
    if (!cropped) return nil;
    NSImage *result = [[NSImage alloc] initWithCGImage:cropped size:NSMakeSize(18,18)];
    CGImageRelease(cropped);
    result.template = YES;
    return result;
}
