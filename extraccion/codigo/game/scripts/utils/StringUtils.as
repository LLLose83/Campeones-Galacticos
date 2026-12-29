package utils
{
   public class StringUtils
   {
      
      private static const MS_TO_SEC:Number = 0.001;
      
      private static const SEC_TO_MIN:Number = 0.01666;
      
      public function StringUtils()
      {
         super();
      }
      
      public static function IntToStr(param1:int, param2:int = 0) : String
      {
         var _loc3_:String = param1.toString();
         while(_loc3_.length < param2)
         {
            _loc3_ = "0" + _loc3_;
         }
         return _loc3_;
      }
      
      public static function NumberToStr(param1:Number, param2:int = 0, param3:int = 0) : String
      {
         var _loc4_:String = param1.toFixed(param3).toString();
         var _loc5_:int = param3 == 0 ? 0 : int(param3 + 1);
         while(_loc4_.length < param2 + _loc5_)
         {
            _loc4_ = "0" + _loc4_;
         }
         return _loc4_;
      }
      
      public static function ToCoord(param1:Number, param2:Number, param3:int = 2) : String
      {
         return "(" + param1.toFixed(param3) + "," + param2.toFixed(param3) + ")";
      }
      
      public static function ToCoord3D(param1:Number, param2:Number, param3:Number, param4:int = 2) : String
      {
         return "(" + param1.toFixed(param4) + "," + param2.toFixed(param4) + "," + param3.toFixed(param4) + ")";
      }
      
      public static function MsToMMSS(param1:int) : String
      {
         return IntToStr(param1 * MS_TO_SEC * SEC_TO_MIN,2) + ":" + IntToStr(param1 * MS_TO_SEC % 60,2);
      }
      
      public static function MsToMMSSDD(param1:int) : String
      {
         return IntToStr(param1 * MS_TO_SEC * SEC_TO_MIN,2) + ":" + NumberToStr(param1 * MS_TO_SEC % 60,2,1);
      }
      
      public static function MsToSS(param1:int) : String
      {
         return IntToStr(Math.ceil(param1 * MS_TO_SEC),2);
      }
      
      public static function ReplaceAllMatches(param1:String, param2:String, param3:String) : String
      {
         return param1.replace(new RegExp(param2,"g"),param3);
      }
   }
}

