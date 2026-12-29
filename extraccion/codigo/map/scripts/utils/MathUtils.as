package utils
{
   public class MathUtils
   {
      
      public static const RAD_TO_DEG:Number = 180 / Math.PI;
      
      public static const DEG_TO_RAD:Number = Math.PI / 180;
      
      public static const TWO_PI:Number = Math.PI * 2;
      
      public static const HALF_PI:Number = Math.PI / 2;
      
      public function MathUtils()
      {
         super();
      }
      
      public static function clamp(param1:Number, param2:Number, param3:Number) : Number
      {
         if(param1 < param2)
         {
            return param2;
         }
         if(param1 > param3)
         {
            return param3;
         }
         return param1;
      }
      
      public static function sign(param1:Number) : int
      {
         if(param1 < 0)
         {
            return -1;
         }
         return 1;
      }
      
      public static function random(param1:Number, param2:Number, param3:Boolean = false) : Number
      {
         var _loc4_:Number = NaN;
         if(param3)
         {
            _loc4_ = Math.floor(param1 + Math.random() * (param2 + 1 - param1));
         }
         else
         {
            _loc4_ = param1 + Math.random() * (param2 - param1);
         }
         return _loc4_;
      }
      
      public static function linearInterpolationY(param1:Number, param2:Number, param3:Number, param4:Number, param5:Number) : Number
      {
         return param1 + (param5 - param3) * (param2 - param1) / (param4 - param3);
      }
   }
}

