package ui
{
   import flash.display.MovieClip;
   import flash.events.*;
   
   public class UIWidget extends EventDispatcher
   {
      
      public static const FADE_IN:String = "OnFadeIn";
      
      public static const FADE_IN_OVER:String = "OnFadeInOver";
      
      public static const FADE_OUT:String = "OnFadeOut";
      
      public static const FADE_OUT_OVER:String = "OnFadeOutOver";
      
      public static const FORTH:String = "OnForth";
      
      public static const BACK:String = "OnBack";
      
      public static const ACTION:String = "OnAction";
      
      public static const SECOND_ACTION:String = "OnSecondAction";
      
      protected var _view:MovieClip = null;
      
      protected var _depth:int = -1;
      
      protected var _hasFadeIn:Boolean = false;
      
      protected var _hasFadeOut:Boolean = false;
      
      public function UIWidget(param1:MovieClip, param2:int = -1)
      {
         super();
         this._view = param1;
         this._depth = param2;
         this.Validate();
         this._view.addEventListener(UIWidget.FADE_IN,this.OnFadeIn);
         this._view.addEventListener(UIWidget.FADE_IN_OVER,this.OnFadeInOver);
         this._view.addEventListener(UIWidget.FADE_OUT,this.OnFadeOut);
         this._view.addEventListener(UIWidget.FADE_OUT_OVER,this.OnFadeOutOver);
         this._view.addEventListener(UIWidget.FORTH,this.OnForth);
         this._view.addEventListener(UIWidget.BACK,this.OnBack);
         this._view.addEventListener(UIWidget.ACTION,this.OnAction);
         this._view.addEventListener(UIWidget.SECOND_ACTION,this.OnSecondAction);
         this.Init();
      }
      
      public function get View() : MovieClip
      {
         return this._view;
      }
      
      public function get Depth() : int
      {
         return this._depth;
      }
      
      public function get HasFadeIn() : Boolean
      {
         return this._hasFadeIn;
      }
      
      public function get HasFadeOut() : Boolean
      {
         return this._hasFadeOut;
      }
      
      public function Init() : void
      {
         this.Validate();
      }
      
      public function Play() : void
      {
         this._view.play();
      }
      
      public function Stop() : void
      {
         this._view.stop();
      }
      
      public function Hide() : void
      {
         this._view.visible = false;
      }
      
      public function Show() : void
      {
         this._view.visible = true;
      }
      
      public function get CompletelyFadedIn() : Boolean
      {
         return this.View.currentLabel == "FadedIn";
      }
      
      public function ShowFadedIn() : void
      {
         if(this._view.currentLabel != "FadedIn")
         {
            this._view.gotoAndStop("FadedIn");
         }
         else
         {
            this.OnFadeInOver(new Event("Dummy"));
         }
         this._view.visible = true;
      }
      
      public function FadeIn() : void
      {
         this._view.visible = true;
         if(this._hasFadeIn)
         {
            this._view.gotoAndPlay("Start");
         }
         else
         {
            this._view.gotoAndStop(1);
            this.OnFadeIn(null);
         }
      }
      
      public function OnFadeIn(param1:Event) : void
      {
         dispatchEvent(param1);
      }
      
      public function OnFadeInOver(param1:Event) : void
      {
         dispatchEvent(param1);
      }
      
      public function FadeOut() : void
      {
         if(this._hasFadeOut)
         {
            this._view.gotoAndPlay("End");
         }
         else
         {
            this._view.gotoAndStop(this._view.totalFrames);
            this.OnFadeOut(null);
         }
      }
      
      public function OnFadeOut(param1:Event) : void
      {
         dispatchEvent(param1);
      }
      
      public function OnFadeOutOver(param1:Event) : void
      {
         dispatchEvent(param1);
         this._view.visible = false;
      }
      
      public function OnAction(param1:Event) : void
      {
         dispatchEvent(param1);
      }
      
      public function OnSecondAction(param1:Event) : void
      {
         dispatchEvent(param1);
      }
      
      public function OnForth(param1:Event) : void
      {
         dispatchEvent(param1);
      }
      
      public function OnBack(param1:Event) : void
      {
         dispatchEvent(param1);
      }
      
      public function Validate() : void
      {
         var _loc1_:int = 0;
         while(_loc1_ < this._view.currentLabels.length)
         {
            if(this._view.currentLabels[_loc1_].name == "Start")
            {
               this._hasFadeIn = true;
            }
            if(this._view.currentLabels[_loc1_].name == "End")
            {
               this._hasFadeOut = true;
            }
            _loc1_++;
         }
      }
   }
}

