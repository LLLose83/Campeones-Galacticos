package ui
{
   import flash.display.MovieClip;
   import flash.events.Event;
   import flash.text.TextField;
   import utils.TextFieldUtils;
   
   public class UISimpleTransition extends UITransition
   {
      
      public function UISimpleTransition(param1:MovieClip, param2:int = -1)
      {
         super(param1,param2);
      }
      
      override public function set Text(param1:String) : void
      {
         var _loc2_:MovieClip = View.getChildByName("textContainer_mc") as MovieClip;
         if(_loc2_ == null)
         {
            return;
         }
         var _loc3_:TextField = _loc2_.getChildByName("text_txt") as TextField;
         if(_loc3_ == null)
         {
            return;
         }
         _loc3_.text = param1;
      }
      
      override public function set HtmlText(param1:String) : void
      {
         var _loc2_:MovieClip = View.getChildByName("textContainer_mc") as MovieClip;
         if(_loc2_ == null)
         {
            return;
         }
         var _loc3_:TextField = _loc2_.getChildByName("text_txt") as TextField;
         if(_loc3_ == null)
         {
            return;
         }
         TextFieldUtils.SetHtmlTextPreservingFormat(_loc3_,param1);
      }
      
      override public function OnFadeIn(param1:Event) : void
      {
         super.OnFadeIn(param1);
      }
      
      override public function OnFadeInOver(param1:Event) : void
      {
         super.OnFadeInOver(param1);
         MainApp.instance.OnGameEvent("SimpleTransitionFadeInOver");
      }
      
      override public function OnFadeOut(param1:Event) : void
      {
         super.OnFadeOut(param1);
         MainApp.instance.OnGameEvent("SimpleTransitionFadeOutBegin");
      }
      
      override public function OnFadeOutOver(param1:Event) : void
      {
         super.OnFadeOutOver(param1);
         MainApp.instance.OnGameEvent("SimpleTransitionFadeOutOver");
      }
   }
}

