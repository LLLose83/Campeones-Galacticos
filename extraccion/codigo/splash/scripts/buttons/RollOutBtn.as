package buttons
{
   import flash.display.MovieClip;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import utils.TextFieldUtils;
   
   public class RollOutBtn extends MovieClip
   {
      
      public var out_mc:MovieClip;
      
      public var up_mc:MovieClip;
      
      public var disabled_mc:MovieClip;
      
      public var down_mc:MovieClip;
      
      public var over_mc:MovieClip;
      
      public var hitArea_mc:MovieClip;
      
      protected var _hitArea:MovieClip = null;
      
      protected var _upMc:MovieClip = null;
      
      protected var _overMc:MovieClip = null;
      
      protected var _downMc:MovieClip = null;
      
      protected var _outMc:MovieClip = null;
      
      protected var _disabledMc:MovieClip = null;
      
      protected var _totalFrames:int = 1;
      
      protected var _overSoundId:String = null;
      
      protected var _outSoundId:String = null;
      
      protected var _clickSoundId:String = null;
      
      public function RollOutBtn(param1:MovieClip = null)
      {
         super();
         this.Construct();
         this.Enable(param1);
      }
      
      private function Construct() : void
      {
         enabled = false;
         mouseEnabled = false;
         this._hitArea = getChildByName("hitArea_mc") as MovieClip;
         if(this._hitArea == null)
         {
            this._hitArea = this;
         }
         else
         {
            this._hitArea.alpha = 0;
         }
         this._hitArea.mouseChildren = false;
         this._upMc = getChildByName("up_mc") as MovieClip;
         this._overMc = getChildByName("over_mc") as MovieClip;
         this._downMc = getChildByName("down_mc") as MovieClip;
         this._outMc = getChildByName("out_mc") as MovieClip;
         this._disabledMc = getChildByName("disabled_mc") as MovieClip;
         if(GameContext.DebugMode)
         {
            this.CheckChildren();
         }
         this._overSoundId = "RollOverSnd";
         this._clickSoundId = "ClickSnd";
      }
      
      public function Enable(param1:MovieClip = null) : void
      {
         if(param1)
         {
            this._hitArea = param1;
         }
         this._hitArea.buttonMode = true;
         this._hitArea.enabled = true;
         this._hitArea.mouseEnabled = true;
         this._hitArea.mouseChildren = false;
         this._hitArea.addEventListener(MouseEvent.MOUSE_DOWN,this.OnMouseDown);
         this._hitArea.addEventListener(MouseEvent.MOUSE_UP,this.OnMouseUp);
         this._hitArea.addEventListener(MouseEvent.ROLL_OVER,this.OnRollOver);
         this._hitArea.addEventListener(MouseEvent.ROLL_OUT,this.OnRollOut);
         this._upMc.visible = false;
         this._overMc.visible = false;
         this._overMc.gotoAndStop(1);
         this._totalFrames = this._overMc.totalFrames;
         this._downMc.visible = false;
         if(this._outMc != null)
         {
            this._outMc.visible = false;
            this._outMc.gotoAndStop(this._totalFrames);
         }
         this.ShowState(this._upMc);
      }
      
      public function Disable() : void
      {
         this._hitArea.buttonMode = false;
         this._hitArea.enabled = false;
         this._hitArea.mouseEnabled = false;
         this._hitArea.removeEventListener(MouseEvent.MOUSE_DOWN,this.OnMouseDown);
         this._hitArea.removeEventListener(MouseEvent.MOUSE_UP,this.OnMouseUp);
         this._hitArea.removeEventListener(MouseEvent.ROLL_OVER,this.OnRollOver);
         this._hitArea.removeEventListener(MouseEvent.ROLL_OUT,this.OnRollOut);
         if(this._disabledMc)
         {
            this.ShowState(this._disabledMc);
         }
         else
         {
            Debugger.Log("Warning: se intenta deshabilitar un boton sin disabled_mc.");
            this.ShowState(this._upMc);
         }
      }
      
      private function ShowState(param1:MovieClip, param2:int = 1) : void
      {
         if(param1 == null || param1.visible)
         {
            return;
         }
         this._outMc.removeEventListener(Event.ENTER_FRAME,this.OnOutEnterFrame);
         this._upMc.visible = false;
         this._overMc.visible = false;
         this._downMc.visible = false;
         this._outMc.visible = false;
         if(this._disabledMc)
         {
            this._disabledMc.visible = false;
         }
         if(param1.currentFrame != param2)
         {
            param1.gotoAndPlay(param2);
         }
         param1.visible = true;
      }
      
      private function OnOutEnterFrame(param1:Event) : void
      {
         if(this._outMc.currentFrame == this._outMc.totalFrames)
         {
            this.ShowState(this._upMc);
         }
      }
      
      private function CheckChildren() : void
      {
         if(this._upMc == null)
         {
            trace("WARNING: No up_mc in button");
         }
         if(this._overMc == null)
         {
            trace("WARNING: No over_mc in button");
         }
         if(this._downMc == null)
         {
            trace("WARNING: No down_mc in button");
         }
         if(this._outMc == null)
         {
            trace("WARNING: No out_mc in button");
         }
      }
      
      public function get HitArea() : MovieClip
      {
         return this._hitArea;
      }
      
      protected function OnMouseDown(param1:MouseEvent) : void
      {
         this.ShowState(this._downMc);
         this._overMc.gotoAndStop(1);
         if(this._outMc != null)
         {
            this._outMc.gotoAndStop(this._totalFrames);
         }
         if(this._clickSoundId)
         {
            Sfx.PlaySound(this._clickSoundId);
         }
         param1.stopPropagation();
      }
      
      protected function OnRollOver(param1:MouseEvent) : void
      {
         var _loc2_:int = this._outMc.totalFrames - this._outMc.currentFrame;
         this.ShowState(this._overMc,_loc2_);
         if(this._outSoundId)
         {
            Sfx.StopSound(this._outSoundId);
         }
         if(this._overSoundId)
         {
            Sfx.StopSound(this._overSoundId);
            Sfx.PlaySound(this._overSoundId);
         }
      }
      
      protected function OnMouseUp(param1:MouseEvent) : void
      {
         var _loc2_:int = this._overMc.totalFrames - this._overMc.currentFrame;
         if(_loc2_ == this._totalFrames - 1)
         {
            _loc2_++;
         }
         this.ShowState(this._outMc,_loc2_);
      }
      
      protected function OnRollOut(param1:MouseEvent) : void
      {
         var _loc2_:int = this._overMc.totalFrames - this._overMc.currentFrame;
         if(_loc2_ == this._totalFrames - 1)
         {
            _loc2_++;
         }
         if(_loc2_ < this._totalFrames)
         {
            this.ShowState(this._outMc,_loc2_);
            this._outMc.addEventListener(Event.ENTER_FRAME,this.OnOutEnterFrame);
         }
         else
         {
            this.ShowState(this._upMc);
         }
         if(this._outSoundId)
         {
            Sfx.PlaySound(this._outSoundId);
         }
      }
      
      public function set Text(param1:String) : *
      {
         this.SetText(getChildByName("textContainer_mc") as MovieClip,param1);
         this.SetText(this._upMc.getChildByName("textContainer_mc") as MovieClip,param1);
         this.SetText(this._downMc.getChildByName("textContainer_mc") as MovieClip,param1);
         this.SetText(this._overMc.getChildByName("textContainer_mc") as MovieClip,param1);
         if(this._outMc != null)
         {
            this.SetText(this._outMc.getChildByName("textContainer_mc") as MovieClip,param1);
         }
      }
      
      public function set HtmlText(param1:String) : *
      {
         this.SetText(getChildByName("textContainer_mc") as MovieClip,param1,true);
         this.SetText(this._upMc.getChildByName("textContainer_mc") as MovieClip,param1,true);
         this.SetText(this._downMc.getChildByName("textContainer_mc") as MovieClip,param1,true);
         this.SetText(this._overMc.getChildByName("textContainer_mc") as MovieClip,param1,true);
         if(this._outMc != null)
         {
            this.SetText(this._outMc.getChildByName("textContainer_mc") as MovieClip,param1,true);
         }
      }
      
      public function get OverSoundId() : String
      {
         return this._overSoundId;
      }
      
      public function set OverSoundId(param1:String) : void
      {
         this._overSoundId = param1;
      }
      
      public function get OutSoundId() : String
      {
         return this._outSoundId;
      }
      
      public function set OutSoundId(param1:String) : void
      {
         this._outSoundId = param1;
      }
      
      public function get clickSoundId() : String
      {
         return this._clickSoundId;
      }
      
      public function set clickSoundId(param1:String) : void
      {
         this._clickSoundId = param1;
      }
      
      private function SetText(param1:MovieClip, param2:String, param3:Boolean = false) : Boolean
      {
         if(param1 == null)
         {
            return false;
         }
         var _loc4_:TextField = param1.getChildByName("text_txt") as TextField;
         if(_loc4_ == null)
         {
            return false;
         }
         if(param3)
         {
            TextFieldUtils.SetHtmlTextPreservingFormat(_loc4_,param2);
         }
         else
         {
            TextFieldUtils.SetTextPreservingFormat(_loc4_,param2);
         }
         return true;
      }
   }
}

