package ui
{
   import buttons.RollOutBtn;
   import flash.display.Bitmap;
   import flash.display.MovieClip;
   import flash.events.Event;
   import flash.events.KeyboardEvent;
   import flash.events.MouseEvent;
   import flash.external.ExternalInterface;
   import flash.text.TextField;
   import txt.TextLoader;
   import utils.TextFieldUtils;
   import view.ScreenModifier;
   
   public class UICodeScreen extends UIWidget
   {
      
      private var _blurBitmap:Bitmap;
      
      public function UICodeScreen(param1:MovieClip, param2:int = -1)
      {
         super(param1,param2);
         RollOutBtn(View.getChildByName("close_btn")).clickSoundId = "ClickSnd";
      }
      
      override public function OnFadeInOver(param1:Event) : void
      {
         super.OnFadeInOver(param1);
         this.AddButtonsEventListeners();
      }
      
      private function AddButtonsEventListeners() : void
      {
         this.beginCodeHandle();
         RollOutBtn(View.getChildByName("close_btn")).HitArea.addEventListener(MouseEvent.CLICK,this.OnCloseButtonClick);
      }
      
      private function RemoveListenersFromButtons() : void
      {
         this.endCodeHandle();
         RollOutBtn(View.getChildByName("close_btn")).HitArea.removeEventListener(MouseEvent.CLICK,this.OnCloseButtonClick);
      }
      
      private function OnCloseButtonClick(param1:MouseEvent) : void
      {
         this.RemoveListenersFromButtons();
         this.FadeOut();
      }
      
      override public function FadeIn() : void
      {
         TextFieldUtils.SetHtmlTextPreservingFormat((View.getChildByName("code_mc") as MovieClip).getChildByName("input_code") as TextField,TextLoader.Instance.Texts["input_code"]);
         this.BlurBack(0);
         super.FadeIn();
      }
      
      override public function ShowFadedIn() : void
      {
         this.BlurBack(0);
         super.ShowFadedIn();
      }
      
      override public function Hide() : void
      {
         this.RemoveBlur();
         this.RemoveListenersFromButtons();
         super.Hide();
      }
      
      override public function FadeOut() : void
      {
         this.UnBlurBack(0);
         this.RemoveListenersFromButtons();
         super.FadeOut();
      }
      
      private function BlurBack(param1:Number) : void
      {
         this.RemoveBlur();
         this._blurBitmap = ScreenModifier.CaptureBackground();
         MovieClip(_view.getChildByName("blurContainer")).addChild(this._blurBitmap);
         ScreenModifier.BlurBitmap(this._blurBitmap,param1);
      }
      
      private function UnBlurBack(param1:Number) : void
      {
         if(this._blurBitmap != null)
         {
            ScreenModifier.UnBlurBitmap(this._blurBitmap,param1,this.RemoveBlur);
         }
      }
      
      private function RemoveBlur() : void
      {
         if(this._blurBitmap != null)
         {
            if(this._blurBitmap.parent != null)
            {
               this._blurBitmap.parent.removeChild(this._blurBitmap);
            }
            this._blurBitmap = null;
         }
      }
      
      private function beginCodeHandle() : void
      {
         var _loc1_:MovieClip = View.getChildByName("code_mc") as MovieClip;
         var _loc2_:TextField = _loc1_.getChildByName("input_code") as TextField;
         _loc2_.addEventListener(MouseEvent.CLICK,this.OnCodeTxtFldClicked);
         RollOutBtn(View.getChildByName("accept_btn")).HitArea.addEventListener(MouseEvent.CLICK,this.OnSendClick);
         View.stage.addEventListener(KeyboardEvent.KEY_UP,this.onKeyUp);
         TextFieldUtils.SetHtmlTextPreservingFormat(_loc2_,TextLoader.Instance.Texts["input_code"]);
      }
      
      private function onKeyUp(param1:KeyboardEvent) : void
      {
         if(param1.keyCode == Input.ENTER || param1.keyCode == Input.NUMPAD_ENTER)
         {
            this.OnSendClick();
         }
      }
      
      private function endCodeHandle() : void
      {
         var _loc1_:MovieClip = View.getChildByName("code_mc") as MovieClip;
         var _loc2_:TextField = _loc1_.getChildByName("input_code") as TextField;
         _loc2_.removeEventListener(MouseEvent.CLICK,this.OnCodeTxtFldClicked);
         RollOutBtn(View.getChildByName("accept_btn")).HitArea.removeEventListener(MouseEvent.CLICK,this.OnSendClick);
         View.stage.removeEventListener(KeyboardEvent.KEY_UP,this.onKeyUp);
      }
      
      private function OnSendClick(param1:MouseEvent = null) : void
      {
         var codeResult:String;
         var e:MouseEvent = param1;
         var codeMc:MovieClip = View.getChildByName("code_mc") as MovieClip;
         var codeInput:TextField = codeMc.getChildByName("input_code") as TextField;
         var code:String = codeInput.text;
         Debugger.Log("code: " + code);
         codeResult = CheatsManager.AddCode(code);
         if(codeResult == CheatsManager.WRONG_CODE || codeResult == CheatsManager.REPEATED_CODE)
         {
            Debugger.Log("TO WRONG");
            codeMc.gotoAndStop("wrong");
            Sfx.StopSound("CodeError");
            Sfx.PlaySound("CodeError");
            GameContext.GlobalStage.addEventListener(Event.ENTER_FRAME,this.CheckCodeResultAnimationEnd);
            RollOutBtn(View.getChildByName("accept_btn")).HitArea.removeEventListener(MouseEvent.CLICK,this.OnSendClick);
            View.stage.removeEventListener(KeyboardEvent.KEY_UP,this.onKeyUp);
         }
         else
         {
            Debugger.Log("TO RIGHT");
            this.ProcessCodeResult(codeResult);
            if(Config.use_tracking)
            {
               Debugger.Log("ANTES DE CALL");
               Debugger.Log("track_code_function: " + ConfigLoader.Instance.Config["track_code_function"]);
               Debugger.Log("track_gameName: " + ConfigLoader.Instance.Config["track_gameName"]);
               Debugger.Log("track_code_source: " + ConfigLoader.Instance.Config["track_code_source"]);
               try
               {
                  ExternalInterface.call(ConfigLoader.Instance.Config["track_code_function"],ConfigLoader.Instance.Config["track_gameName"],ConfigLoader.Instance.Config["track_code_source"],code.toLowerCase(),null);
               }
               catch(e:*)
               {
                  Debugger.Log("Error: " + e);
                  trace("Error: " + e);
               }
               Debugger.Log("DESPUES");
            }
         }
         codeInput.addEventListener(MouseEvent.CLICK,this.OnCodeTxtFldClicked);
      }
      
      private function ProcessCodeResult(param1:String) : void
      {
         var _loc2_:Array = null;
         _loc2_ = param1.split("-");
         switch(String(_loc2_[0]))
         {
            case "alien":
               UIFactory.Instance.MapReward.SetUpAlienWon(String(_loc2_[1]),false);
               break;
            case "item":
               UIFactory.Instance.MapReward.SetUpItemWon(String(_loc2_[1]),false);
               break;
            case "gold":
               UIFactory.Instance.MapReward.SetUpGoldWon(int(_loc2_[1]),false);
               break;
            case "xp":
               UIFactory.Instance.MapReward.SetUpXPWon(int(_loc2_[1]),false);
         }
         this.RemoveListenersFromButtons();
         this.FadeOut();
         UIFactory.Instance.MapReward.onConfirmation = null;
         UIFactory.Instance.MapReward.FadeIn();
         Sfx.PlaySound("CodeCorrect");
      }
      
      private function CheckCodeResultAnimationEnd(param1:Event) : void
      {
         var _loc3_:MovieClip = null;
         var _loc2_:MovieClip = (View.getChildByName("code_mc") as MovieClip).getChildByName("inner_mc") as MovieClip;
         if(Boolean(_loc2_) && _loc2_.currentFrame == _loc2_.totalFrames)
         {
            GameContext.GlobalStage.removeEventListener(Event.ENTER_FRAME,this.CheckCodeResultAnimationEnd);
            _loc3_ = View.getChildByName("code_mc") as MovieClip;
            _loc3_.gotoAndStop("idle");
            RollOutBtn(View.getChildByName("accept_btn")).HitArea.addEventListener(MouseEvent.CLICK,this.OnSendClick);
            View.stage.addEventListener(KeyboardEvent.KEY_UP,this.onKeyUp);
         }
      }
      
      private function OnCodeTxtFldClicked(param1:MouseEvent) : void
      {
         var _loc2_:MovieClip = View.getChildByName("code_mc") as MovieClip;
         var _loc3_:TextField = _loc2_.getChildByName("input_code") as TextField;
         _loc3_.removeEventListener(MouseEvent.CLICK,this.OnCodeTxtFldClicked);
         _loc3_.text = "";
      }
   }
}

