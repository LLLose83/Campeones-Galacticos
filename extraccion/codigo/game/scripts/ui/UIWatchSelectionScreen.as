package ui
{
   import buttons.RollOutBtn;
   import buttons.SoundButton;
   import flash.display.Bitmap;
   import flash.display.MovieClip;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import tutorial.TutorialManager;
   import txt.TextLoader;
   import view.ScreenModifier;
   
   public class UIWatchSelectionScreen extends UIWidget
   {
      
      private var _wrist:MovieClip;
      
      private var _watchSelected:String;
      
      private var _blurBitmap:Bitmap;
      
      public function UIWatchSelectionScreen(param1:MovieClip, param2:int = -1)
      {
         super(param1,param2);
         this.Initialize();
         MovieClip(_view.getChildByName("watchContainer")).addEventListener("watchOutEnd",this.onWatchOutEnd);
         RollOutBtn(View.getChildByName("close_btn")).clickSoundId = "ClickSnd";
         Sfx.AddSoundButton(SoundButton(View.getChildByName("sound_btn")));
      }
      
      private function Initialize() : void
      {
         var _loc1_:MovieClip = null;
         var _loc2_:int = 0;
         _loc1_ = MovieClip(_view.getChildByName("watchContainer"));
         _loc2_ = 0;
         while(_loc2_ < _loc1_.numChildren)
         {
            MovieClip(_loc1_.getChildByName("Watch" + (_loc2_ + 1))).addEventListener("watchOutEnd",this.onWatchOutEnd);
            _loc2_++;
         }
         MovieClip(_view.getChildByName("title")).mouseChildren = false;
         MovieClip(_view.getChildByName("title")).mouseEnabled = false;
         MovieClip(_view.getChildByName("description")).mouseEnabled = false;
         MovieClip(_view.getChildByName("description")).mouseEnabled = false;
      }
      
      private function onWatchOutEnd(param1:Event) : void
      {
         if(MovieClip(param1.target).name == this._watchSelected)
         {
            MovieClip(param1.target).gotoAndStop("selected");
         }
         else
         {
            MovieClip(param1.target).gotoAndStop("idle");
         }
      }
      
      override public function OnFadeInOver(param1:Event) : void
      {
         super.OnFadeInOver(param1);
         this.AddButtonsEventListeners();
      }
      
      private function AddButtonsEventListeners() : void
      {
         var _loc1_:MovieClip = null;
         var _loc2_:MovieClip = null;
         var _loc3_:int = 0;
         RollOutBtn(View.getChildByName("close_btn")).HitArea.addEventListener(MouseEvent.CLICK,this.OnCloseButtonClick);
         RollOutBtn(View.getChildByName("accept_btn")).HitArea.addEventListener(MouseEvent.CLICK,this.OnAcceptButtonClick);
         _loc1_ = MovieClip(_view.getChildByName("watchContainer"));
         _loc3_ = 0;
         while(_loc3_ < _loc1_.numChildren)
         {
            if("Watch" + (_loc3_ + 1) == GameManager.Instance.player.watchID)
            {
               MovieClip(_loc1_.getChildByName("Watch" + (_loc3_ + 1))).gotoAndStop("selected");
            }
            else
            {
               MovieClip(_loc1_.getChildByName("Watch" + (_loc3_ + 1))).gotoAndStop("idle");
            }
            _loc2_ = MovieClip(MovieClip(_loc1_.getChildByName("Watch" + (_loc3_ + 1))).getChildByName("hitArea_mc"));
            _loc2_.addEventListener(MouseEvent.MOUSE_OVER,this.onOverWatch);
            _loc2_.addEventListener(MouseEvent.MOUSE_OUT,this.onOutWatch);
            _loc2_.addEventListener(MouseEvent.CLICK,this.onWatchClick);
            _loc2_.buttonMode = true;
            _loc3_++;
         }
         this._watchSelected = GameManager.Instance.player.watchID;
      }
      
      private function onWatchClick(param1:MouseEvent) : void
      {
         var _loc2_:MovieClip = null;
         MovieClip(MovieClip(_view.getChildByName("watchContainer")).getChildByName(this._watchSelected)).gotoAndStop("idle");
         _loc2_ = MovieClip(param1.target.parent);
         MovieClip(this._wrist.getChildByName("watch")).gotoAndStop(_loc2_.name);
         this._watchSelected = _loc2_.name;
         MovieClip(MovieClip(_view.getChildByName("watchContainer")).getChildByName(this._watchSelected)).gotoAndStop("selected");
         Sfx.PlaySound("WatchSelectedSnd");
      }
      
      private function onOutWatch(param1:MouseEvent) : void
      {
         var _loc2_:MovieClip = null;
         _loc2_ = MovieClip(param1.target.parent);
         if(_loc2_.name != this._watchSelected)
         {
            _loc2_.gotoAndPlay("out");
         }
         MovieClip(this._wrist.getChildByName("watch")).gotoAndStop(this._watchSelected);
      }
      
      private function onOverWatch(param1:MouseEvent) : void
      {
         var _loc2_:MovieClip = null;
         _loc2_ = MovieClip(param1.target.parent);
         if(_loc2_.name != this._watchSelected)
         {
            Sfx.PlaySound("RollOverWatchSnd");
            _loc2_.gotoAndPlay("over");
         }
         MovieClip(this._wrist.getChildByName("watch")).gotoAndStop(_loc2_.name);
      }
      
      private function RemoveListenersFromButtons() : void
      {
         var _loc1_:MovieClip = null;
         var _loc2_:MovieClip = null;
         var _loc3_:int = 0;
         RollOutBtn(View.getChildByName("close_btn")).HitArea.removeEventListener(MouseEvent.CLICK,this.OnCloseButtonClick);
         RollOutBtn(View.getChildByName("accept_btn")).HitArea.removeEventListener(MouseEvent.CLICK,this.OnAcceptButtonClick);
         _loc1_ = MovieClip(_view.getChildByName("watchContainer"));
         _loc3_ = 0;
         while(_loc3_ < _loc1_.numChildren)
         {
            _loc2_ = MovieClip(MovieClip(_loc1_.getChildByName("Watch" + (_loc3_ + 1))).getChildByName("hitArea_mc"));
            _loc2_.removeEventListener(MouseEvent.MOUSE_OVER,this.onOverWatch);
            _loc2_.removeEventListener(MouseEvent.MOUSE_OUT,this.onOutWatch);
            _loc2_.removeEventListener(MouseEvent.CLICK,this.onWatchClick);
            _loc3_++;
         }
      }
      
      private function OnAcceptButtonClick(param1:MouseEvent) : void
      {
         GameManager.Instance.player.watchID = this._watchSelected;
         Persistence.setValue("playerWatch",this._watchSelected);
         UIFactory.Instance.Map.UpdatePlayerWatch();
         TutorialManager.Instance.StepComplete(TutorialManager.STEP_WATCH_SELECTION);
         this.RemoveListenersFromButtons();
         this.FadeOut();
      }
      
      private function OnCloseButtonClick(param1:MouseEvent) : void
      {
         this.RemoveListenersFromButtons();
         this.FadeOut();
      }
      
      override public function FadeIn() : void
      {
         this.SetUp();
         UIFactory.Instance.Map.PopUpOpen();
         super.FadeIn();
      }
      
      override public function ShowFadedIn() : void
      {
         this.SetUp();
         UIFactory.Instance.Map.PopUpOpen();
         super.ShowFadedIn();
      }
      
      override public function OnFadeOutOver(param1:Event) : void
      {
         super.OnFadeOutOver(param1);
         if(TutorialManager.Instance.IsActive())
         {
            TutorialManager.Instance.ShowCurrentStep();
         }
      }
      
      private function SetUp() : void
      {
         var _loc1_:MovieClip = null;
         var _loc2_:MovieClip = null;
         var _loc3_:int = 0;
         _loc1_ = MovieClip(_view.getChildByName("watchContainer"));
         _loc3_ = 0;
         while(_loc3_ < _loc1_.numChildren)
         {
            _loc2_ = MovieClip(_loc1_.getChildByName("Watch" + (_loc3_ + 1)));
            _loc2_.gotoAndStop("idle");
            MovieClip(_loc2_.getChildByName("watchBase")).gotoAndStop("Watch" + (_loc3_ + 1));
            TextField(MovieClip(_loc2_.getChildByName("watchName")).getChildByName("name_txt")).text = String(TextLoader.Instance.Texts["Watch" + (_loc3_ + 1) + "Name"]);
            _loc3_++;
         }
         this._wrist = MovieClip(_view.getChildByName("wrist"));
         MovieClip(this._wrist.getChildByName("watch")).gotoAndStop(GameManager.Instance.player.watchID);
         _view.getChildByName("close_btn").visible = !TutorialManager.Instance.IsActive();
         Sfx.PlaySound("MapOpenTournamentSnd");
      }
      
      override public function Hide() : void
      {
         this.RemoveBlur();
         this.RemoveListenersFromButtons();
         super.Hide();
      }
      
      override public function FadeOut() : void
      {
         UIFactory.Instance.Map.PopUpClose();
         this.RemoveListenersFromButtons();
         super.FadeOut();
      }
      
      private function BlurBack(param1:Number) : void
      {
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
   }
}

