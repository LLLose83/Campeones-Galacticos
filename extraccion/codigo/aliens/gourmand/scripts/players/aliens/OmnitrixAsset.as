package players.aliens
{
   import flash.display.DisplayObjectContainer;
   import flash.display.MovieClip;
   
   public class OmnitrixAsset extends MovieClip
   {
      
      public function OmnitrixAsset()
      {
         var _loc1_:DisplayObjectContainer = null;
         var _loc2_:String = null;
         var _loc3_:Boolean = false;
         _loc1_ = parent;
         _loc3_ = true;
         while(_loc1_ != null && _loc3_)
         {
            if(_loc1_ is AlienView)
            {
               _loc3_ = false;
               _loc2_ = AlienView(_loc1_).omnitrixIndex;
            }
            else if(_loc1_ is AlienViewScreen)
            {
               _loc3_ = false;
               _loc2_ = AlienViewScreen(_loc1_).omnitrixIndex;
            }
            else
            {
               _loc1_ = _loc1_.parent;
            }
         }
         gotoAndStop(_loc2_);
         super();
      }
   }
}

