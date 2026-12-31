package {
    import flash.display.DisplayObject;
    import flash.display.MovieClip;
    import flash.display.Sprite;
    import flash.events.Event;
    import flash.filters.BevelFilter;
    import flash.filters.BlurFilter;
    import flash.filters.DropShadowFilter;
    import flash.filters.GradientBevelFilter;
    import flash.filters.GradientGlowFilter;
    import flash.utils.ByteArray;
    import flash.utils.describeType;

    public dynamic class FilterAngles extends MovieClip {
        public function FilterAngles() {
            addEventListener(Event.ENTER_FRAME, observe);
        }

        private function observe(e:Event):void {
            removeEventListener(Event.ENTER_FRAME, observe);
            testAngleAccessors();
            testScriptReadback();
            testCopyAndReassignment();
            testTimelineReadback();
            trace("// Done");
        }

        private function testAngleAccessors():void {
            trace("== Angle accessors ==");
            var sprite:Sprite = new Sprite();
            for each (var filter:* in [
                new DropShadowFilter(4, 361.25),
                new BevelFilter(4, 361.25),
                new GradientBevelFilter(4, 361.25),
                new GradientGlowFilter(4, 361.25)
            ]) {
                var description:XML = describeType(filter);
                var constructorAngle:Number = filter.angle;
                filter.angle = -720.125;
                sprite.filters = [new BlurFilter(), filter];
                trace(description.@name, "constructor", constructorAngle, "setter", filter.angle,
                    "clone", filter.clone().angle, "readback", sprite.filters[1].angle,
                    "access", description.accessor.(@name == "angle").@access);
                filter.angle = Infinity;
                sprite.filters = [filter];
                trace("infinity isNaN", isNaN(filter.angle), isNaN(sprite.filters[0].angle));
            }
        }

        private function testScriptReadback():void {
            trace("== Script-created filters ==");
            var sprite:Sprite = new Sprite();
            var shadow:DropShadowFilter = new DropShadowFilter(4, 45);
            sprite.filters = [shadow];
            trace("script angle 45", sprite.filters[0].angle);

            shadow = new DropShadowFilter(4, 0.24845600000003287);
            sprite.filters = [shadow];
            trace("fractional angle bits", numberBits(shadow.angle), numberBits(sprite.filters[0].angle));

            shadow = new DropShadowFilter(4, -360);
            sprite.filters = [shadow];
            trace("-360 angle bits", numberBits(shadow.angle), numberBits(sprite.filters[0].angle));
        }

        private function testCopyAndReassignment():void {
            trace("== Copies and reassignment ==");
            var sprite:Sprite = new Sprite();
            var shadow:DropShadowFilter = new DropShadowFilter(4, 45.000001);
            sprite.filters = [shadow];
            var copy:DropShadowFilter = sprite.filters[0];
            shadow.angle = 45.000002;
            trace("copy", sprite.filters[0].angle, copy.angle);
            sprite.filters = [shadow];
            trace("reassignment", sprite.filters[0].angle, copy.angle);
            sprite.filters = [];
            trace("clear", sprite.filters.length);
        }

        private function testTimelineReadback():void {
            trace("== Timeline filters ==");
            for each (var name:String in ["shadow45", "gradientWide"]) {
                var child:DisplayObject = getChildByName(name);
                var tagged:Array = child.filters;
                child.filters = tagged;
                trace(name, tagged[0].angle, child.filters[0].angle, tagged[0].clone().angle);
            }
        }

        private function numberBits(value:Number):String {
            var bytes:ByteArray = new ByteArray();
            bytes.writeDouble(value);
            bytes.position = 0;
            var high:String = ("00000000" + bytes.readUnsignedInt().toString(16)).slice(-8);
            var low:String = ("00000000" + bytes.readUnsignedInt().toString(16)).slice(-8);
            return high + low;
        }
    }
}
