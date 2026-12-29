package ui.battle
{
   import flash.display.MovieClip;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import players.effects.Effect;
   import players.effects.EffectsFactory;
   import txt.TextLoader;
   
   public class EffectsHUD
   {
      
      private var _view:MovieClip;
      
      private var _effects:Array;
      
      private var _activeAnimations:int;
      
      private var _onCompleteUpdate:Function;
      
      private var _onEnterEnd:Function;
      
      public function EffectsHUD(param1:MovieClip)
      {
         var _loc2_:MovieClip = null;
         super();
         this._view = param1;
         this._activeAnimations = 0;
         this._view.visible = false;
         this._effects = new Array();
         this._view.getChildByName("positive").visible = false;
         this._view.getChildByName("negative").visible = false;
         MovieClip(this._view.getChildByName("positive")).mouseEnabled = false;
         MovieClip(this._view.getChildByName("positive")).mouseChildren = false;
         MovieClip(this._view.getChildByName("negative")).mouseEnabled = false;
         MovieClip(this._view.getChildByName("negative")).mouseChildren = false;
         var _loc3_:int = 1;
         while(_loc3_ <= 4)
         {
            _loc2_ = MovieClip(this._view.getChildByName("effect" + _loc3_));
            MovieClip(_loc2_.getChildByName("effectContainer")).gotoAndStop("none");
            _loc2_.addEventListener("enterEnd",this.onEnterEnd);
            _loc2_.addEventListener("exitEnd",this.onExitEnd);
            _loc2_.addEventListener("hitEnd",this.onHitEnd);
            _loc2_.getChildByName("hitArea_mc").addEventListener(MouseEvent.MOUSE_OVER,this.onMouseOverEffect);
            _loc2_.getChildByName("hitArea_mc").addEventListener(MouseEvent.MOUSE_OUT,this.onMouseOutEffect);
            _loc3_++;
         }
      }
      
      private function onMouseOverEffect(param1:MouseEvent) : void
      {
         var _loc2_:MovieClip = null;
         var _loc3_:String = null;
         var _loc4_:MovieClip = null;
         _loc2_ = MovieClip(MovieClip(param1.target.parent).getChildByName("effectContainer"));
         _loc3_ = _loc2_.currentLabel;
         if(_loc3_ != "none")
         {
            if(_loc3_ == EffectsFactory.HP_REGENERATION || _loc2_.currentLabel == EffectsFactory.INVULNERABILITY)
            {
               _loc4_ = MovieClip(this._view.getChildByName("positive"));
            }
            else
            {
               _loc4_ = MovieClip(this._view.getChildByName("negative"));
            }
            _loc4_.visible = true;
            _loc4_.x = param1.target.parent.x;
            _loc4_.y = -28;
            TextField(_loc4_.getChildByName("effectName_txt")).text = String(TextLoader.Instance.Texts["Effect_" + _loc2_.currentLabel]).toUpperCase();
         }
      }
      
      private function onMouseOutEffect(param1:MouseEvent) : void
      {
         this._view.getChildByName("positive").visible = false;
         this._view.getChildByName("negative").visible = false;
      }
      
      private function onEnterEnd(param1:Event) : void
      {
         if(this._onEnterEnd != null)
         {
            this._onEnterEnd();
         }
      }
      
      private function onExitEnd(param1:Event) : void
      {
         --this._activeAnimations;
         MovieClip(param1.target).gotoAndStop("idle");
         MovieClip(MovieClip(param1.target).getChildByName("effectContainer")).gotoAndStop("none");
         if(this._activeAnimations <= 0)
         {
            this.RelocateEffects();
         }
         this.CheckStateComplete();
      }
      
      public function Reset() : void
      {
         this._effects = new Array();
         this.RelocateEffects();
      }
      
      private function RelocateEffects() : void
      {
         var _loc1_:MovieClip = null;
         var _loc2_:int = 1;
         while(_loc2_ <= 4)
         {
            _loc1_ = MovieClip(this._view.getChildByName("effect" + _loc2_));
            if(_loc2_ <= this._effects.length)
            {
               MovieClip(_loc1_.getChildByName("effectContainer")).gotoAndStop(String(this._effects[_loc2_ - 1]));
            }
            else
            {
               MovieClip(_loc1_.getChildByName("effectContainer")).gotoAndStop("none");
            }
            _loc2_++;
         }
         this._view.visible = this._effects.length > 0;
      }
      
      private function onHitEnd(param1:Event) : void
      {
         MovieClip(param1.target).gotoAndStop("idle");
         --this._activeAnimations;
         this.CheckStateComplete();
      }
      
      public function ShowNewEffect(param1:String, param2:Function) : void
      {
         var _loc3_:MovieClip = null;
         this._onEnterEnd = param2;
         this._effects.push(param1);
         _loc3_ = MovieClip(this._view.getChildByName("effect" + this._effects.length));
         this._view.visible = true;
         if(_loc3_ != null)
         {
            MovieClip(_loc3_.getChildByName("effectContainer")).gotoAndStop(param1);
            _loc3_.gotoAndPlay("enter");
         }
         else
         {
            this._onEnterEnd();
         }
      }
      
      public function EffectsHitted(param1:Array, param2:Function) : void
      {
         var _loc3_:String = null;
         this._onCompleteUpdate = param2;
         this._activeAnimations = param1.length;
         if(this._activeAnimations > 0)
         {
            for each(_loc3_ in param1)
            {
               this.ShowEffectHits(_loc3_);
            }
         }
         else
         {
            this.CheckStateComplete();
         }
      }
      
      public function EffectsGone(param1:Array, param2:Function) : void
      {
         var _loc3_:String = null;
         this._onCompleteUpdate = param2;
         this._activeAnimations = param1.length;
         if(this._activeAnimations > 0)
         {
            for each(_loc3_ in param1)
            {
               this.ShowEffectGone(_loc3_);
            }
            for each(_loc3_ in param1)
            {
               this.DeleteEffect(_loc3_);
            }
         }
         else
         {
            this.CheckStateComplete();
         }
      }
      
      public function SetCurrentEffects(param1:Vector.<Effect>) : void
      {
         var _loc2_:Effect = null;
         this._effects = new Array();
         for each(_loc2_ in param1)
         {
            if(_loc2_.isStateEffect)
            {
               this._effects.push(_loc2_.id);
            }
         }
         this.RelocateEffects();
      }
      
      private function ShowEffectHits(param1:String) : void
      {
         var _loc2_:MovieClip = null;
         var _loc3_:int = 0;
         _loc3_ = this.SearchEffectIndex(param1);
         if(_loc3_ != -1)
         {
            _loc2_ = MovieClip(this._view.getChildByName("effect" + (_loc3_ + 1)));
            _loc2_.gotoAndPlay("affect");
         }
         else
         {
            --this._activeAnimations;
            this.CheckStateComplete();
         }
      }
      
      private function ShowEffectGone(param1:String) : void
      {
         var _loc2_:MovieClip = null;
         var _loc3_:int = 0;
         _loc3_ = this.SearchEffectIndex(param1);
         if(_loc3_ != -1)
         {
            _loc2_ = MovieClip(this._view.getChildByName("effect" + (_loc3_ + 1)));
            _loc2_.gotoAndPlay("exit");
         }
         else
         {
            --this._activeAnimations;
            this.CheckStateComplete();
         }
      }
      
      private function DeleteEffect(param1:String) : void
      {
         var _loc2_:int = 0;
         _loc2_ = this.SearchEffectIndex(param1);
         if(_loc2_ != -1)
         {
            this._effects.splice(_loc2_,1);
         }
      }
      
      private function SearchEffectIndex(param1:String) : int
      {
         var _loc2_:int = 0;
         var _loc3_:Boolean = false;
         _loc2_ = 0;
         _loc3_ = true;
         while(_loc3_ && _loc2_ < this._effects.length)
         {
            if(String(this._effects[_loc2_]) == param1)
            {
               _loc3_ = false;
            }
            else
            {
               _loc2_++;
            }
         }
         if(_loc3_)
         {
            return -1;
         }
         return _loc2_;
      }
      
      private function CheckStateComplete() : void
      {
         if(this._activeAnimations <= 0)
         {
            if(this._onCompleteUpdate != null)
            {
               this._onCompleteUpdate();
            }
         }
      }
      
      public function Destroy() : void
      {
         var _loc1_:MovieClip = null;
         var _loc2_:int = 1;
         while(_loc2_ <= 4)
         {
            _loc1_ = MovieClip(this._view.getChildByName("effect" + _loc2_));
            _loc1_.removeEventListener("enterEnd",this.onEnterEnd);
            _loc1_.removeEventListener("exitEnd",this.onExitEnd);
            _loc1_.removeEventListener("hitEnd",this.onHitEnd);
            _loc1_.getChildByName("hitArea_mc").removeEventListener(MouseEvent.MOUSE_OVER,this.onMouseOverEffect);
            _loc1_.getChildByName("hitArea_mc").removeEventListener(MouseEvent.MOUSE_OUT,this.onMouseOutEffect);
            _loc2_++;
         }
         this._view = null;
         this._effects = null;
         this._onCompleteUpdate = null;
         this._onEnterEnd = null;
      }
   }
}

