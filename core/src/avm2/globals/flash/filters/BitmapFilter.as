package flash.filters {
    [Ruffle(InstanceAllocator)]
    public class BitmapFilter {
        internal static native function normalizeAngleToRadians(value:Number):Number;

        public function clone():BitmapFilter {
            return null;
        }
    }
}
