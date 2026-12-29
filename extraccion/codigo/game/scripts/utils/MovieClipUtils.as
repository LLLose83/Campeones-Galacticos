package utils
{
   import flash.display.DisplayObject;
   import flash.display.DisplayObjectContainer;
   import flash.display.MovieClip;
   import flash.geom.Point;
   
   public class MovieClipUtils
   {
      
      private static const POINT_ZERO:Point = new Point(0,0);
      
      private static var _instance:MovieClipUtils = null;
      
      private var _container:Array;
      
      private var _stop:Boolean = false;
      
      public function MovieClipUtils(param1:SingletonEnforcer)
      {
         super();
         this.Reset();
      }
      
      public static function get Instance() : MovieClipUtils
      {
         if(_instance == null)
         {
            _instance = new MovieClipUtils(new SingletonEnforcer());
         }
         return _instance;
      }
      
      public static function ScreenPosition(param1:DisplayObject) : Point
      {
         return param1.localToGlobal(POINT_ZERO).subtract(GameContext.GlobalScreenPos);
      }
      
      public static function Remove(param1:DisplayObject) : void
      {
         if(param1 != null && param1.parent != null)
         {
            param1.parent.removeChild(param1);
         }
      }
      
      public static function GlobalPos(param1:DisplayObject) : Point
      {
         return param1.localToGlobal(POINT_ZERO);
      }
      
      public static function ToRandomFrame(param1:MovieClip, param2:Boolean = false) : void
      {
         var _loc3_:int = Math.ceil(Math.random() * param1.totalFrames);
         if(param1.currentFrame != _loc3_)
         {
            param1.gotoAndPlay(_loc3_);
         }
         else if(param2)
         {
            param1.play();
         }
      }
      
      public static function Empty(param1:DisplayObjectContainer) : void
      {
         var _loc2_:* = param1.numChildren;
         while(_loc2_--)
         {
            param1.removeChildAt(0);
         }
      }
      
      public static function ChangeParent(param1:DisplayObject, param2:DisplayObjectContainer, param3:Boolean = true) : void
      {
         var _loc5_:Point = null;
         var _loc4_:Point = param3 ? param1.localToGlobal(POINT_ZERO) : null;
         param2.addChild(param1);
         if(param3)
         {
            _loc5_ = param2.globalToLocal(_loc4_);
            param1.x = _loc5_.x;
            param1.y = _loc5_.y;
         }
      }
      
      public static function GetRelativePos(param1:DisplayObject, param2:DisplayObject) : Point
      {
         var _loc3_:Point = param1.localToGlobal(POINT_ZERO);
         return param2.globalToLocal(_loc3_);
      }
      
      public static function AnimationEnded(param1:MovieClip) : Boolean
      {
         return Boolean(param1) && param1.currentFrame == param1.totalFrames;
      }
      
      public static function LocalRectToString(param1:DisplayObject) : String
      {
         return "(" + param1.x.toFixed(2) + ", " + param1.y.toFixed(2) + ", " + (param1.x + param1.width).toFixed(2) + ", " + (param1.y + param1.height).toFixed(2) + ")";
      }
      
      public function get Stop() : Boolean
      {
         return this._stop;
      }
      
      public function Reset() : void
      {
         this._container = new Array();
      }
      
      public function AddMovieClip(param1:MovieClip) : void
      {
         this._container.push(param1);
      }
      
      public function RemoveMovieClip(param1:MovieClip) : void
      {
         var _loc2_:int = 0;
         if(this._container.length == 0)
         {
            return;
         }
         while(_loc2_ < this._container.length)
         {
            this._container.splice(_loc2_,1);
            _loc2_++;
         }
      }
      
      public function AnimationMovieClipStop() : void
      {
         var _loc1_:MovieClip = null;
         if(this._container.length == 0)
         {
            return;
         }
         for each(_loc1_ in this._container)
         {
            _loc1_.stop();
         }
         this._stop = true;
      }
      
      public function AnimationMovieClipStart() : void
      {
         var _loc1_:MovieClip = null;
         if(this._container.length == 0)
         {
            return;
         }
         for each(_loc1_ in this._container)
         {
            _loc1_.play();
         }
         this._stop = false;
      }
      
      public function AnimationMovieClip(param1:MovieClip, param2:Boolean = false, param3:Boolean = false) : void
      {
         if(param1 == null)
         {
            return;
         }
         if(param2 && !param3)
         {
            param1.stop();
         }
         if(param3 && !param2)
         {
            param1.play();
         }
      }
   }
}

class SingletonEnforcer
{
   
   public function SingletonEnforcer()
   {
      super();
   }
}
