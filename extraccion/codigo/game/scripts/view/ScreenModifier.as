package view
{
   import com.greensock.TweenMax;
   import com.greensock.events.TweenEvent;
   import flash.display.Bitmap;
   import flash.display.BitmapData;
   import flash.display.DisplayObject;
   import flash.geom.Matrix;
   import flash.geom.Rectangle;
   
   public class ScreenModifier
   {
      
      private static var _extraFunction:Function;
      
      private static var _blurTween:TweenMax = null;
      
      private static var _unBlurTween:TweenMax = null;
      
      public function ScreenModifier()
      {
         super();
      }
      
      public static function CaptureBackground() : Bitmap
      {
         var _loc3_:Bitmap = null;
         var _loc1_:Rectangle = new Rectangle(-50,-50,GameContext.GameWidth + 100,GameContext.GameWidth + 100);
         var _loc2_:BitmapData = new BitmapData(_loc1_.width,_loc1_.height,false,0);
         _loc3_ = new Bitmap();
         var _loc4_:Matrix = new Matrix();
         _loc4_.translate(-_loc1_.x,-_loc1_.y);
         _loc2_.draw(GameContext.GameSprite,_loc4_);
         _loc3_.bitmapData = _loc2_;
         _loc3_.x = _loc1_.x;
         _loc3_.y = _loc1_.y;
         _loc3_.visible = true;
         return _loc3_;
      }
      
      public static function BlurBitmap(param1:Bitmap, param2:Number = 1) : void
      {
         if(_unBlurTween != null)
         {
            _unBlurTween.pause();
            _unBlurTween = null;
         }
         _blurTween = TweenMax.to(param1,param2,{"blurFilter":{
            "blurX":3,
            "blurY":3,
            "quality":3
         }});
      }
      
      public static function UnBlurBitmap(param1:Bitmap, param2:Number = 0.6, param3:Function = null) : void
      {
         if(_blurTween != null)
         {
            _blurTween.pause();
            _blurTween = null;
         }
         _extraFunction = param3;
         _unBlurTween = TweenMax.to(param1,param2,{
            "blurFilter":{
               "blurX":0,
               "blurY":0,
               "quality":3,
               "remove":true
            },
            "onCompleteListener":HideBitmap
         });
      }
      
      public static function BWBitmap(param1:Bitmap, param2:Number = 1) : void
      {
         TweenMax.to(param1,param2,{"colorMatrixFilter":{
            "contrast":1.2,
            "saturation":0
         }});
      }
      
      public static function UnBWBitmap(param1:Bitmap, param2:Number = 0.6) : void
      {
         TweenMax.to(param1,param2,{"colorMatrixFilter":{
            "contrast":1,
            "saturation":1,
            "remove":true,
            "onCompleteListener":HideBitmap
         }});
      }
      
      private static function HideBitmap(param1:TweenEvent) : void
      {
         if(_extraFunction is Function)
         {
            _extraFunction();
         }
         _extraFunction = null;
         DisplayObject(param1.target.target).visible = false;
      }
   }
}

