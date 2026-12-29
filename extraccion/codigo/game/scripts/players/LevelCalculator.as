package players
{
   public class LevelCalculator
   {
      
      public function LevelCalculator()
      {
         super();
      }
      
      public static function GetPlayerLevel(param1:int) : int
      {
         var _loc2_:Boolean = false;
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         _loc2_ = true;
         _loc3_ = 1;
         while(_loc2_ && _loc3_ < 99)
         {
            _loc4_ = GetPlayerLevelMaxXP(_loc3_);
            if(param1 < _loc4_)
            {
               _loc2_ = false;
            }
            else
            {
               _loc3_++;
            }
         }
         return _loc3_;
      }
      
      public static function GetPlayerLevelMaxXP(param1:int) : int
      {
         var _loc2_:int = 0;
         if(param1 < 99)
         {
            _loc2_ = int(0.8 * Math.pow(param1 + 1,3)) * 3;
         }
         else
         {
            _loc2_ = int(0.8 * Math.pow(99,3)) * 3;
         }
         if(_loc2_ < 0)
         {
            _loc2_ = 0;
         }
         return _loc2_;
      }
      
      public static function GetAlienLevel(param1:int) : int
      {
         var _loc2_:Boolean = false;
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         _loc2_ = true;
         _loc3_ = 1;
         while(_loc2_ && _loc3_ < 99)
         {
            _loc4_ = GetAlienLevelMaxXP(_loc3_);
            if(param1 < _loc4_)
            {
               _loc2_ = false;
            }
            else
            {
               _loc3_++;
            }
         }
         return _loc3_;
      }
      
      public static function GetAlienLevelMaxXP(param1:int) : int
      {
         var _loc2_:int = 0;
         if(param1 < 99)
         {
            _loc2_ = int(0.8 * Math.pow(param1 + 1,3));
         }
         else
         {
            _loc2_ = int(0.8 * Math.pow(99,3));
         }
         if(_loc2_ < 0)
         {
            _loc2_ = 0;
         }
         return _loc2_;
      }
   }
}

