package ui.battle
{
   import battle.Battle;
   import com.greensock.TweenLite;
   import com.greensock.easing.*;
   import flash.display.DisplayObject;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import players.aliens.Alien;
   import players.aliens.AlienInfo;
   import players.effects.EffectsFactory;
   import players.items.Item;
   import players.skills.Skill;
   import txt.TextLoader;
   import ui.HUDManager;
   
   public class BattleHUD
   {
      
      private var _view:MovieClip;
      
      private var _battle:Battle;
      
      private var _attackMenuMc:MovieClip;
      
      private var _defenseMenuMc:MovieClip;
      
      private var _itemsMenu:MovieClip;
      
      private var _shadow:MovieClip;
      
      private var _aliensMenu:MovieClip;
      
      private var _actionsButtonsMc:MovieClip;
      
      private var _player1AlienInfoMc:MovieClip;
      
      private var _player1AlienStatsMc:MovieClip;
      
      private var _player1AlienSwapMc:MovieClip;
      
      private var _player2AlienInfoMc:MovieClip;
      
      private var _player2AlienStatsMc:MovieClip;
      
      private var _player2AlienSwapMc:MovieClip;
      
      private var _currentMenuShown:String;
      
      private var _currentMenuSkills:Vector.<Skill>;
      
      private var _currentMenuItems:Vector.<Item>;
      
      private var _effectsDisplayer:EffectsDisplayer;
      
      private var _effectsHUDPlayer1:EffectsHUD;
      
      private var _effectsHUDPlayer2:EffectsHUD;
      
      private var _aliensP1Infos:Vector.<AlienInfo>;
      
      private var _aliensP2Infos:Vector.<AlienInfo>;
      
      private var _skillDisplayer:SkillDisplayer;
      
      private var _playerInventoryItems:Vector.<Item>;
      
      private var _playerInventoryIndexOffset:int;
      
      private var _itemSelected:Item;
      
      private var _alienSelectedIndex:int;
      
      private var _secondaryStatsAreAfected:Boolean;
      
      private var _blocker:Sprite;
      
      private var _menuHider:MovieClip;
      
      private var _alienMarker1:MovieClip;
      
      private var _alienMarker2:MovieClip;
      
      private var _activeMenu:MovieClip;
      
      private var _onMenuOutOver:Function;
      
      private var _attackButtonState:String;
      
      private var _defenseButtonState:String;
      
      private var _itemButtonState:String;
      
      private var _p1StatsVisible:Boolean;
      
      private var _p1StatsVisibleX:Number;
      
      private var _p1StatsHiddenX:Number;
      
      private var _p2StatsVisible:Boolean;
      
      private var _p2StatsVisibleX:Number;
      
      private var _p2StatsHiddenX:Number;
      
      private var _p1SwapsVisible:Boolean;
      
      private var _p1SwapsVisibleX:Number;
      
      private var _p1SwapsHiddenX:Number;
      
      private var _p2SwapsVisible:Boolean;
      
      private var _p2SwapsVisibleX:Number;
      
      private var _p2SwapsHiddenX:Number;
      
      private var _onStatsUpdateComplete:Function;
      
      private var _animationsActive:int;
      
      private var _onItemFxEnd:Function;
      
      public function BattleHUD()
      {
         super();
      }
      
      public function Initialize(param1:Battle) : void
      {
         this._battle = param1;
         this._view = ExternalLoader.Instance.GetNewInstance("HUDBattleAsset","battlehud.swf") as MovieClip;
         MovieClip(HUDManager.Instance.View.getChildByName("BattleHUDContainer")).addChild(this._view);
         this._attackMenuMc = MovieClip(this._view.getChildByName("AttackMenu"));
         this._defenseMenuMc = MovieClip(this._view.getChildByName("DefenseMenu"));
         this._itemsMenu = MovieClip(this._view.getChildByName("ItemsMenu"));
         this._shadow = MovieClip(this._view.getChildByName("shadow"));
         this._shadow.visible = false;
         this._shadow.mouseEnabled = false;
         this._shadow.mouseChildren = false;
         this._aliensMenu = MovieClip(this._view.getChildByName("AliensMenu"));
         this._actionsButtonsMc = MovieClip(this._view.getChildByName("ActionsButtons"));
         this._player1AlienInfoMc = MovieClip(this._view.getChildByName("P1_alien_info"));
         this._player1AlienStatsMc = MovieClip(this._view.getChildByName("P1_alien_stats"));
         this._player1AlienSwapMc = MovieClip(this._view.getChildByName("swapButtonsP1"));
         this._player2AlienInfoMc = MovieClip(this._view.getChildByName("P2_alien_info"));
         this._player2AlienStatsMc = MovieClip(this._view.getChildByName("P2_alien_stats"));
         this._player2AlienSwapMc = MovieClip(this._view.getChildByName("swapButtonsP2"));
         this._alienMarker1 = ExternalLoader.Instance.GetNewInstance("Alien1MarkerAsset","battlehud.swf") as MovieClip;
         this._alienMarker2 = ExternalLoader.Instance.GetNewInstance("Alien2MarkerAsset","battlehud.swf") as MovieClip;
         MovieClip(MovieClip(this._alienMarker1.getChildByName("wrist")).getChildByName("watch")).gotoAndStop(GameManager.Instance.player.watchID);
         this._effectsHUDPlayer1 = new EffectsHUD(MovieClip(this._view.getChildByName("effectsHUDPlayer1")));
         this._effectsHUDPlayer2 = new EffectsHUD(MovieClip(this._view.getChildByName("effectsHUDPlayer2")));
         this._effectsDisplayer = new EffectsDisplayer(this);
         this._skillDisplayer = new SkillDisplayer(this._view);
         this._blocker = new Sprite();
         this._blocker.graphics.beginFill(0,0);
         this._blocker.graphics.drawRect(0,0,GameContext.GameWidth,GameContext.GameHeight);
         this._blocker.graphics.endFill();
         this.InitializeActionsButtons();
         this.InitializeActionsMenu();
         this.InitializeItemsMenu();
         this.InitializeAliensMenu();
         this.InitializeSwapButtons();
         this._attackMenuMc.addEventListener("menuOutOver",this.onMenuOutOver);
         this._defenseMenuMc.addEventListener("menuOutOver",this.onMenuOutOver);
         this._itemsMenu.addEventListener("menuOutOver",this.onMenuOutOver);
         this._aliensMenu.addEventListener("menuOutOver",this.onMenuOutOver);
         this._p1StatsVisible = true;
         this._p2StatsVisible = true;
         this._p1SwapsVisible = true;
         this._p2SwapsVisible = true;
         this._p1StatsVisibleX = this._player1AlienStatsMc.getChildByName("stats").x;
         this._p1StatsHiddenX = this._player1AlienStatsMc.getChildByName("stats").x - Number(ConfigLoader.Instance.Config["StatsDeltaX"]);
         this._p2StatsVisibleX = this._player2AlienStatsMc.getChildByName("stats").x;
         this._p2StatsHiddenX = this._player2AlienStatsMc.getChildByName("stats").x + Number(ConfigLoader.Instance.Config["StatsDeltaX"]);
         this._p1SwapsVisibleX = this._player1AlienSwapMc.x;
         this._p1SwapsHiddenX = this._player1AlienSwapMc.x - Number(ConfigLoader.Instance.Config["SwapsDeltaX"]);
         this._p2SwapsVisibleX = this._player2AlienSwapMc.x;
         this._p2SwapsHiddenX = this._player2AlienSwapMc.x + Number(ConfigLoader.Instance.Config["SwapsDeltaX"]);
         this.HideAll();
      }
      
      private function onMenuOutOver(param1:Event) : void
      {
         var _loc2_:Function = null;
         if(this._activeMenu)
         {
            this._activeMenu.visible = false;
            this._activeMenu = null;
         }
         if(this._onMenuOutOver != null)
         {
            _loc2_ = this._onMenuOutOver;
            this._onMenuOutOver = null;
            _loc2_();
         }
      }
      
      private function SetAllPlayerOptionsToIdle() : void
      {
         if(this._attackButtonState != "blocked")
         {
            this._attackButtonState = "idle";
         }
         if(this._defenseButtonState != "blocked")
         {
            this._defenseButtonState = "idle";
         }
         this._itemButtonState = "idle";
         MovieClip(this._actionsButtonsMc.getChildByName("attack_btn")).gotoAndStop(this._attackButtonState);
         MovieClip(this._actionsButtonsMc.getChildByName("defend_btn")).gotoAndStop(this._defenseButtonState);
         MovieClip(this._actionsButtonsMc.getChildByName("item_btn")).gotoAndStop(this._itemButtonState);
      }
      
      public function GetAlienMarker(param1:int) : MovieClip
      {
         if(param1 == 1)
         {
            return this._alienMarker1;
         }
         return this._alienMarker2;
      }
      
      private function InitializeItemsMenu() : void
      {
         var _loc1_:MovieClip = null;
         var _loc2_:int = 0;
         MovieClip(MovieClip(this._itemsMenu.getChildByName("upBtn")).getChildByName("hitArea_mc")).addEventListener(MouseEvent.CLICK,this.onItemsMenuScrollUpClick);
         MovieClip(MovieClip(this._itemsMenu.getChildByName("upBtn")).getChildByName("hitArea_mc")).addEventListener(MouseEvent.MOUSE_OVER,this.onItemsMenuScrollOver);
         MovieClip(MovieClip(this._itemsMenu.getChildByName("upBtn")).getChildByName("hitArea_mc")).addEventListener(MouseEvent.MOUSE_OUT,this.onItemsMenuScrollOut);
         MovieClip(MovieClip(this._itemsMenu.getChildByName("downBtn")).getChildByName("hitArea_mc")).addEventListener(MouseEvent.CLICK,this.onItemsMenuScrollDownClick);
         MovieClip(MovieClip(this._itemsMenu.getChildByName("downBtn")).getChildByName("hitArea_mc")).addEventListener(MouseEvent.MOUSE_OVER,this.onItemsMenuScrollOver);
         MovieClip(MovieClip(this._itemsMenu.getChildByName("downBtn")).getChildByName("hitArea_mc")).addEventListener(MouseEvent.MOUSE_OUT,this.onItemsMenuScrollOut);
         _loc2_ = 1;
         while(_loc2_ <= 4)
         {
            _loc1_ = MovieClip(MovieClip(this._itemsMenu.getChildByName("option" + _loc2_)).getChildByName("hitArea_mc"));
            _loc1_.buttonMode = true;
            _loc1_.addEventListener(MouseEvent.CLICK,this.onItemSelected);
            _loc1_.addEventListener(MouseEvent.ROLL_OVER,this.onItemRollOver);
            _loc1_.addEventListener(MouseEvent.ROLL_OUT,this.onItemRollOut);
            MovieClip(MovieClip(this._itemsMenu.getChildByName("option" + _loc2_)).getChildByName("base")).addEventListener("outEnd",this.onItemOutEnd);
            _loc2_++;
         }
      }
      
      private function onItemsMenuScrollOut(param1:MouseEvent) : void
      {
         MovieClip(param1.target.parent).gotoAndPlay("out");
      }
      
      private function onItemsMenuScrollOver(param1:MouseEvent) : void
      {
         Sfx.StopSound("RollOverSnd");
         Sfx.PlaySound("RollOverSnd");
         MovieClip(param1.target.parent).gotoAndPlay("over");
      }
      
      private function onItemsMenuScrollUpClick(param1:MouseEvent) : void
      {
         Sfx.PlaySound("ScrollUpBtnSnd");
         --this._playerInventoryIndexOffset;
         this.UpdateItemsScroll();
      }
      
      private function onItemsMenuScrollDownClick(param1:MouseEvent) : void
      {
         Sfx.PlaySound("ScrollDownBtnSnd");
         ++this._playerInventoryIndexOffset;
         this.UpdateItemsScroll();
      }
      
      private function onItemRollOut(param1:MouseEvent) : void
      {
         var _loc2_:MovieClip = null;
         _loc2_ = MovieClip(MovieClip(param1.target.parent).getChildByName("base"));
         _loc2_.gotoAndPlay("out");
         this.HideStatsIndicators(1);
         this.HideStatsIndicators(2);
      }
      
      private function onItemRollOver(param1:MouseEvent) : void
      {
         var _loc3_:MovieClip = null;
         var _loc2_:int = int(param1.target.parent.name.substr(6,1)) - 1;
         _loc3_ = MovieClip(MovieClip(param1.target.parent).getChildByName("base"));
         _loc3_.gotoAndPlay("over");
         this.HideStatsIndicators(1);
         this.HideStatsIndicators(2);
         this.ShowP1StatsChangeIndicators(this._playerInventoryItems[this._playerInventoryIndexOffset + _loc2_].GetStatsAffectedByEffects());
         Sfx.StopSound("RollOverSnd");
         Sfx.PlaySound("RollOverSnd");
      }
      
      private function InitializeAliensMenu() : void
      {
         var _loc1_:MovieClip = null;
         var _loc2_:int = 0;
         _loc2_ = 1;
         while(_loc2_ <= 4)
         {
            _loc1_ = MovieClip(MovieClip(this._aliensMenu.getChildByName("option" + _loc2_)).getChildByName("hitArea_mc"));
            _loc1_.buttonMode = true;
            _loc1_.addEventListener(MouseEvent.CLICK,this.onAlienSelected);
            _loc1_.addEventListener(MouseEvent.ROLL_OVER,this.onAlienRollOver);
            _loc1_.addEventListener(MouseEvent.ROLL_OUT,this.onAlienRollOut);
            MovieClip(MovieClip(this._aliensMenu.getChildByName("option" + _loc2_)).getChildByName("base")).addEventListener("outEnd",this.onAlienOutEnd);
            _loc2_++;
         }
      }
      
      private function onAlienRollOut(param1:MouseEvent) : void
      {
         var _loc2_:MovieClip = null;
         _loc2_ = MovieClip(MovieClip(param1.target.parent).getChildByName("base"));
         _loc2_.gotoAndPlay("out");
         if(this._currentMenuShown == "aliensItem" || this._currentMenuShown == "aliensNext")
         {
            this.SetStatsVisibility(1,false);
         }
      }
      
      private function onAlienRollOver(param1:MouseEvent) : void
      {
         var _loc3_:Alien = null;
         var _loc4_:MovieClip = null;
         var _loc2_:int = int(param1.target.parent.name.substr(6,1)) - 1;
         _loc3_ = this._battle.GetPlayerAlienByIndex(1,_loc2_);
         _loc4_ = MovieClip(MovieClip(param1.target.parent).getChildByName("base"));
         _loc4_.gotoAndPlay("over");
         if(_loc3_.currentHp > 0)
         {
            this.SetP1StatsAlienStats(_loc3_);
            this.SetStatsVisibility(1,true);
            if(this._currentMenuShown == "aliensItems")
            {
               this.ShowP1StatsChangeIndicators(this._itemSelected.GetStatsAffectedByEffects());
            }
         }
         Sfx.StopSound("RollOverSnd");
         Sfx.PlaySound("RollOverSnd");
      }
      
      private function onItemSelected(param1:MouseEvent) : void
      {
         var _loc2_:int = 0;
         Sfx.PlaySound("ClickSnd");
         _loc2_ = int(param1.target.parent.name.substr(6,1)) - 1;
         this._itemSelected = this._playerInventoryItems[this._playerInventoryIndexOffset + _loc2_];
         this.SetStatsVisibility(1,false);
         this.SetStatsVisibility(2,false);
         if(this._itemSelected.targetable)
         {
            this._itemsMenu.gotoAndPlay("out");
            this._onMenuOutOver = this.ShowAliensMenuForItem;
         }
         else
         {
            this._itemsMenu.gotoAndPlay("out");
            this._shadow.gotoAndPlay("out");
            this._currentMenuShown = "";
            this._menuHider.visible = false;
            this.SetAllPlayerOptionsToIdle();
            this._battle.AlienUsedItem(this._itemSelected,this._battle.GetAlienIndex(1,this._battle.GetPlayerAlien(1)));
         }
      }
      
      private function FadeOutActionsButtons() : void
      {
         this._actionsButtonsMc.gotoAndPlay("out");
      }
      
      public function ShowAliensMenuForItem() : void
      {
         var _loc1_:MovieClip = null;
         var _loc2_:Vector.<Alien> = null;
         var _loc3_:Alien = null;
         var _loc4_:int = 0;
         this._currentMenuShown = "aliensItem";
         this._menuHider.visible = true;
         this._activeMenu = this._aliensMenu;
         this.SetStatsVisibility(1,false);
         this.SetStatsVisibility(2,false);
         _loc2_ = this._battle.GetPlayerAliens(1);
         _loc4_ = 1;
         while(_loc4_ <= 4)
         {
            _loc1_ = MovieClip(MovieClip(this._aliensMenu.getChildByName("option" + _loc4_)).getChildByName("base"));
            if(_loc4_ <= _loc2_.length)
            {
               _loc3_ = _loc2_[_loc4_ - 1];
               MovieClip(_loc1_.getChildByName("face_container")).gotoAndStop(_loc3_.id);
               TextField(MovieClip(_loc1_.getChildByName("alienName")).getChildByName("alienNameTxt")).text = _loc3_.name;
               TextField(MovieClip(_loc1_.getChildByName("level")).getChildByName("value")).text = String(_loc3_.level);
               this.UpdateBasicStatBar(_loc3_.hp,_loc3_.currentHp,MovieClip(_loc1_.getChildByName("hp_value")),MovieClip(_loc1_.getChildByName("hp_bar")));
               this.UpdateBasicStatBar(_loc3_.mp,_loc3_.currentMp,MovieClip(_loc1_.getChildByName("mp_value")),MovieClip(_loc1_.getChildByName("mp_bar")));
               if(_loc3_.currentHp > 0)
               {
                  _loc1_.getChildByName("altered").visible = _loc3_.isAffectedByEnemyStateEffect();
                  _loc1_.gotoAndStop("alien");
                  if(this._itemSelected.id == Item.ITEM_REVIVE)
                  {
                     MovieClip(MovieClip(this._aliensMenu.getChildByName("option" + _loc4_)).getChildByName("hitArea_mc")).visible = false;
                  }
                  else if(this._itemSelected.id == Item.ITEM_SWITCH)
                  {
                     MovieClip(MovieClip(this._aliensMenu.getChildByName("option" + _loc4_)).getChildByName("hitArea_mc")).visible = this._battle.GetPlayerAlien(1) != _loc3_;
                  }
                  else if(this._itemSelected.id == Item.ITEM_PURIFY)
                  {
                     MovieClip(MovieClip(this._aliensMenu.getChildByName("option" + _loc4_)).getChildByName("hitArea_mc")).visible = _loc3_.isAffectedByEnemyStateEffect();
                  }
                  else
                  {
                     MovieClip(MovieClip(this._aliensMenu.getChildByName("option" + _loc4_)).getChildByName("hitArea_mc")).visible = true;
                  }
               }
               else
               {
                  _loc1_.gotoAndStop("defeated");
                  _loc1_.getChildByName("altered").visible = false;
                  MovieClip(MovieClip(this._aliensMenu.getChildByName("option" + _loc4_)).getChildByName("hitArea_mc")).visible = this._itemSelected.id == Item.ITEM_REVIVE;
               }
               MovieClip(_loc1_.getChildByName("face_container")).gotoAndStop(_loc3_.id);
            }
            else
            {
               _loc1_.gotoAndStop("empty");
               MovieClip(MovieClip(this._aliensMenu.getChildByName("option" + _loc4_)).getChildByName("hitArea_mc")).visible = false;
            }
            _loc4_++;
         }
         this._aliensMenu.getChildByName("item_info").visible = true;
         TextField(MovieClip(this._aliensMenu.getChildByName("title_mc")).getChildByName("titleTxt")).text = String(TextLoader.Instance.Texts["AliensMenuTitle"]);
         TextField(MovieClip(MovieClip(this._aliensMenu.getChildByName("item_info")).getChildByName("optionLabel")).getChildByName("optionNameTxt")).text = this._itemSelected.name;
         MovieClip(MovieClip(this._aliensMenu.getChildByName("item_info")).getChildByName("icon_container")).gotoAndStop(this._itemSelected.id);
         this._aliensMenu.visible = true;
         this._aliensMenu.gotoAndPlay("in");
      }
      
      public function ShowAliensMenuForNextAlien() : void
      {
         var _loc1_:MovieClip = null;
         var _loc2_:Vector.<Alien> = null;
         var _loc3_:Alien = null;
         var _loc4_:int = 0;
         this._currentMenuShown = "aliensNext";
         this._activeMenu = this._aliensMenu;
         this.SetBlock(false);
         this.SetStatsVisibility(1,false);
         this.SetStatsVisibility(2,false);
         this.SetSwapsVisibility(1,false);
         this.SetSwapsVisibility(2,false);
         _loc2_ = this._battle.GetPlayerAliens(1);
         _loc4_ = 1;
         while(_loc4_ <= 4)
         {
            _loc1_ = MovieClip(MovieClip(this._aliensMenu.getChildByName("option" + _loc4_)).getChildByName("base"));
            if(_loc4_ <= _loc2_.length)
            {
               _loc3_ = _loc2_[_loc4_ - 1];
               MovieClip(_loc1_.getChildByName("face_container")).gotoAndStop(_loc3_.id);
               _loc1_.getChildByName("altered").visible = _loc3_.isAffectedByEnemyStateEffect();
               TextField(MovieClip(_loc1_.getChildByName("alienName")).getChildByName("alienNameTxt")).text = _loc3_.name;
               TextField(MovieClip(_loc1_.getChildByName("level")).getChildByName("value")).text = "LVL " + _loc3_.level;
               this.UpdateBasicStatBar(_loc3_.hp,_loc3_.currentHp,MovieClip(_loc1_.getChildByName("hp_value")),MovieClip(_loc1_.getChildByName("hp_bar")));
               this.UpdateBasicStatBar(_loc3_.mp,_loc3_.currentMp,MovieClip(_loc1_.getChildByName("mp_value")),MovieClip(_loc1_.getChildByName("mp_bar")));
               if(_loc3_.currentHp > 0)
               {
                  _loc1_.gotoAndStop("alien");
                  MovieClip(MovieClip(this._aliensMenu.getChildByName("option" + _loc4_)).getChildByName("hitArea_mc")).visible = true;
               }
               else
               {
                  _loc1_.gotoAndStop("defeated");
                  MovieClip(MovieClip(this._aliensMenu.getChildByName("option" + _loc4_)).getChildByName("hitArea_mc")).visible = false;
               }
               MovieClip(_loc1_.getChildByName("face_container")).gotoAndStop(_loc3_.id);
            }
            else
            {
               _loc1_.gotoAndStop("empty");
               MovieClip(MovieClip(this._aliensMenu.getChildByName("option" + _loc4_)).getChildByName("hitArea_mc")).visible = false;
            }
            _loc4_++;
         }
         this._aliensMenu.getChildByName("item_info").visible = false;
         TextField(MovieClip(this._aliensMenu.getChildByName("title_mc")).getChildByName("titleTxt")).text = String(TextLoader.Instance.Texts["AliensMenuTitleDefeat"]);
         this._actionsButtonsMc.visible = false;
         this._aliensMenu.visible = true;
         this._aliensMenu.gotoAndPlay("in");
      }
      
      private function onAlienSelected(param1:MouseEvent) : void
      {
         Sfx.PlaySound("ClickSnd");
         this.SetBlock(true);
         this._menuHider.visible = false;
         this.SetAllPlayerOptionsToIdle();
         this._alienSelectedIndex = int(param1.target.parent.name.substr(6,1)) - 1;
         this.SetP1StatsAlienStats(this._battle.GetPlayerAlienByIndex(1,this._alienSelectedIndex));
         if(this._currentMenuShown == "aliensItem")
         {
            this._battle.AlienUsedItem(this._itemSelected,this._alienSelectedIndex);
         }
         else
         {
            this.SetBlock(true);
            this._aliensMenu.gotoAndPlay("out");
            this.SetStatsVisibility(1,false);
            this._battle.SwapAlien(1,this._alienSelectedIndex);
         }
         this._shadow.gotoAndPlay("out");
         this._currentMenuShown = "";
      }
      
      public function SetBlock(param1:Boolean) : void
      {
         if(param1)
         {
            this._view.addChild(this._blocker);
         }
         else if(this._blocker.parent != null)
         {
            this._blocker.parent.removeChild(this._blocker);
         }
      }
      
      public function SetUpForItemEffects(param1:Boolean) : void
      {
         this._currentMenuShown = "";
         this._menuHider.visible = false;
         if(param1)
         {
            this._aliensMenu.gotoAndPlay("out");
         }
         this.HideStatsIndicators(1);
         this.HideStatsIndicators(2);
         this.SetStatsVisibility(1,this._secondaryStatsAreAfected);
         this.SetStatsVisibility(2,false);
      }
      
      public function HideAliensMenu(param1:Boolean, param2:Function = null) : void
      {
         if(!param1)
         {
            this._onMenuOutOver = param2;
            this._aliensMenu.gotoAndPlay("out");
         }
         else if(param2 != null)
         {
            param2();
         }
      }
      
      public function SetUpForItemSwap() : void
      {
         this._currentMenuShown = "";
         this._menuHider.visible = false;
         this._aliensMenu.gotoAndPlay("out");
         this.SetBlock(true);
         this.HideStatsIndicators(1);
         this.HideStatsIndicators(2);
         this.SetStatsVisibility(1,false);
         this.SetStatsVisibility(2,false);
         this.SetSwapsVisibility(1,true);
         this.SetSwapsVisibility(2,true);
      }
      
      private function InitializeActionsMenu() : void
      {
         var _loc1_:MovieClip = null;
         var _loc2_:int = 0;
         _loc2_ = 1;
         while(_loc2_ <= 4)
         {
            _loc1_ = MovieClip(MovieClip(this._attackMenuMc.getChildByName("option" + _loc2_)).getChildByName("hitArea_mc"));
            _loc1_.buttonMode = true;
            _loc1_.addEventListener(MouseEvent.CLICK,this.onOptionSelected);
            _loc1_.addEventListener(MouseEvent.ROLL_OVER,this.onOptionRollOver);
            _loc1_.addEventListener(MouseEvent.ROLL_OUT,this.onOptionRollOut);
            MovieClip(MovieClip(this._attackMenuMc.getChildByName("option" + _loc2_)).getChildByName("base")).addEventListener("outEnd",this.onAttackOutEnd);
            _loc2_++;
         }
         _loc2_ = 1;
         while(_loc2_ <= 4)
         {
            _loc1_ = MovieClip(MovieClip(this._defenseMenuMc.getChildByName("option" + _loc2_)).getChildByName("hitArea_mc"));
            _loc1_.buttonMode = true;
            _loc1_.addEventListener(MouseEvent.CLICK,this.onOptionSelected);
            _loc1_.addEventListener(MouseEvent.ROLL_OVER,this.onOptionRollOver);
            _loc1_.addEventListener(MouseEvent.ROLL_OUT,this.onOptionRollOut);
            MovieClip(MovieClip(this._defenseMenuMc.getChildByName("option" + _loc2_)).getChildByName("base")).addEventListener("outEnd",this.onDefenseOutEnd);
            _loc2_++;
         }
      }
      
      private function onAttackOutEnd(param1:Event) : void
      {
         MovieClip(param1.target).gotoAndStop("attack");
      }
      
      private function onDefenseOutEnd(param1:Event) : void
      {
         MovieClip(param1.target).gotoAndStop("defense");
      }
      
      private function onItemOutEnd(param1:Event) : void
      {
         MovieClip(param1.target).gotoAndStop("item");
      }
      
      private function onAlienOutEnd(param1:Event) : void
      {
         var _loc3_:Alien = null;
         var _loc2_:int = int(param1.target.parent.name.substr(6,1)) - 1;
         _loc3_ = this._battle.GetPlayerAlienByIndex(1,_loc2_);
         if(_loc3_.currentHp > 0)
         {
            MovieClip(param1.target).gotoAndStop("alien");
         }
         else
         {
            MovieClip(param1.target).gotoAndStop("defeated");
         }
      }
      
      private function onOptionRollOut(param1:MouseEvent) : void
      {
         var _loc2_:MovieClip = null;
         _loc2_ = MovieClip(MovieClip(param1.target.parent).getChildByName("base"));
         _loc2_.gotoAndPlay("out");
         this.HideStatsIndicators(1);
         this.HideStatsIndicators(2);
      }
      
      private function onOptionRollOver(param1:MouseEvent) : void
      {
         var _loc2_:MovieClip = null;
         var _loc3_:MovieClip = null;
         var _loc4_:int = 0;
         var _loc5_:String = null;
         var _loc6_:Array = null;
         var _loc7_:String = null;
         var _loc8_:String = null;
         var _loc9_:MovieClip = null;
         var _loc10_:int = 0;
         _loc2_ = MovieClip(MovieClip(param1.target.parent).getChildByName("base"));
         _loc2_.gotoAndPlay("over");
         this.HideStatsIndicators(1);
         this.HideStatsIndicators(2);
         Sfx.StopSound("RollOverSnd");
         Sfx.PlaySound("RollOverSnd");
         if(this._currentMenuShown != "item")
         {
            _loc4_ = int(param1.target.parent.name.substr(6,1)) - 1;
            _loc5_ = this._currentMenuSkills[_loc4_].GetStatsAffectedByEffects();
            if(_loc5_ != "")
            {
               if(this._currentMenuShown == "Defense")
               {
                  _loc3_ = this._player1AlienStatsMc;
               }
               else
               {
                  _loc3_ = this._player2AlienStatsMc;
               }
               _loc6_ = _loc5_.split(",");
               _loc10_ = 0;
               while(_loc10_ < _loc6_.length)
               {
                  _loc8_ = String(_loc6_[_loc10_]).substring(1,String(_loc6_[_loc10_]).length);
                  if(_loc8_ == "hp" || _loc8_ == "mp")
                  {
                     _loc9_ = MovieClip(_loc3_.getChildByName(_loc8_ + "Indicator"));
                  }
                  else
                  {
                     _loc9_ = MovieClip(MovieClip(_loc3_.getChildByName("stats")).getChildByName(_loc8_ + "Indicator"));
                  }
                  if(_loc9_ != null)
                  {
                     _loc7_ = String(_loc6_[_loc10_]).substring(0,1);
                     if(_loc7_ == "+")
                     {
                        _loc9_.gotoAndStop("down");
                        _loc9_.gotoAndStop("up");
                     }
                     else
                     {
                        _loc9_.gotoAndStop("up");
                        _loc9_.gotoAndStop("down");
                     }
                     _loc9_.visible = true;
                  }
                  _loc10_++;
               }
            }
         }
      }
      
      private function onOptionSelected(param1:MouseEvent) : void
      {
         var _loc2_:int = int(param1.target.parent.name.substr(6,1)) - 1;
         this.SetStatsVisibility(1,false);
         this.SetStatsVisibility(2,false);
         if(this._currentMenuShown != "item")
         {
            this._activeMenu.gotoAndPlay("out");
            this._onMenuOutOver = this.FadeOutActionsButtons;
            this._battle.AlienUsedSkill(this._currentMenuSkills[_loc2_]);
         }
         this._currentMenuShown = "";
         this._menuHider.visible = false;
         this._shadow.gotoAndPlay("out");
         Sfx.PlaySound("ClickSnd");
      }
      
      private function InitializeActionsButtons() : void
      {
         var _loc1_:MovieClip = null;
         this._menuHider = MovieClip(this._view.getChildByName("menuHider_mc"));
         this._menuHider.visible = false;
         this._menuHider.addEventListener(MouseEvent.CLICK,this.onMenuHiderClick);
         MovieClip(this._actionsButtonsMc.getChildByName("attack_btn")).addEventListener("outEnd",this.onAttackButtonOutEnd);
         _loc1_ = MovieClip(MovieClip(this._actionsButtonsMc.getChildByName("attack_btn")).getChildByName("hitArea_mc"));
         _loc1_.buttonMode = true;
         _loc1_.addEventListener(MouseEvent.CLICK,this.onAttackButtonClick);
         _loc1_.addEventListener(MouseEvent.MOUSE_OVER,this.onActionButtonOver);
         _loc1_.addEventListener(MouseEvent.MOUSE_OUT,this.onActionButtonOut);
         MovieClip(this._actionsButtonsMc.getChildByName("defend_btn")).addEventListener("outEnd",this.onDefenseButtonOutEnd);
         _loc1_ = MovieClip(MovieClip(this._actionsButtonsMc.getChildByName("defend_btn")).getChildByName("hitArea_mc"));
         _loc1_.buttonMode = true;
         _loc1_.addEventListener(MouseEvent.CLICK,this.onDefenseButtonClick);
         _loc1_.addEventListener(MouseEvent.MOUSE_OVER,this.onActionButtonOver);
         _loc1_.addEventListener(MouseEvent.MOUSE_OUT,this.onActionButtonOut);
         MovieClip(this._actionsButtonsMc.getChildByName("item_btn")).addEventListener("outEnd",this.onItemButtonOutEnd);
         _loc1_ = MovieClip(MovieClip(this._actionsButtonsMc.getChildByName("item_btn")).getChildByName("hitArea_mc"));
         _loc1_.buttonMode = true;
         _loc1_.addEventListener(MouseEvent.CLICK,this.onItemsButtonClick);
         _loc1_.addEventListener(MouseEvent.MOUSE_OVER,this.onActionButtonOver);
         _loc1_.addEventListener(MouseEvent.MOUSE_OUT,this.onActionButtonOut);
      }
      
      private function onItemButtonOutEnd(param1:Event) : void
      {
         MovieClip(this._actionsButtonsMc.getChildByName("item_btn")).gotoAndStop(this._itemButtonState);
      }
      
      private function onDefenseButtonOutEnd(param1:Event) : void
      {
         MovieClip(this._actionsButtonsMc.getChildByName("defend_btn")).gotoAndStop(this._defenseButtonState);
      }
      
      private function onAttackButtonOutEnd(param1:Event) : void
      {
         MovieClip(this._actionsButtonsMc.getChildByName("attack_btn")).gotoAndStop(this._attackButtonState);
      }
      
      private function onActionButtonOver(param1:MouseEvent) : void
      {
         if(MovieClip(param1.target.parent).currentLabel != "idleselected")
         {
            MovieClip(param1.target.parent).gotoAndPlay("over");
            Sfx.StopSound("RollOverAtkDefItemBtnSnd");
            Sfx.PlaySound("RollOverAtkDefItemBtnSnd");
         }
      }
      
      private function onActionButtonOut(param1:MouseEvent) : void
      {
         if(MovieClip(param1.target.parent).currentLabel != "idleselected")
         {
            MovieClip(param1.target.parent).gotoAndPlay("out");
         }
      }
      
      private function onMenuHiderClick(param1:MouseEvent) : void
      {
         this.SetAllPlayerOptionsToIdle();
         this._currentMenuShown = "";
         this._menuHider.visible = false;
         this._activeMenu.gotoAndPlay("out");
         this._shadow.gotoAndPlay("out");
         this.SetStatsVisibility(1,false);
         this.SetStatsVisibility(2,false);
         this.SetSwapsVisibility(1,true);
         this.SetSwapsVisibility(2,true);
      }
      
      private function onAttackButtonClick(param1:MouseEvent) : void
      {
         if(this._currentMenuShown != "Attack")
         {
            this.ShowActionsMenu("Attack");
            this._itemsMenu.visible = false;
            this._aliensMenu.visible = false;
            this.SetStatsVisibility(1,false);
            this.SetStatsVisibility(2,true);
            this.SetSwapsVisibility(1,false);
            this.SetSwapsVisibility(2,false);
         }
         else
         {
            this.SetAllPlayerOptionsToIdle();
            this._itemsMenu.visible = false;
            this._aliensMenu.visible = false;
            this._activeMenu.gotoAndPlay("out");
            this._shadow.gotoAndPlay("out");
            this._currentMenuShown = "";
            this._menuHider.visible = false;
            this.SetStatsVisibility(1,false);
            this.SetStatsVisibility(2,false);
            this.SetSwapsVisibility(1,true);
            this.SetSwapsVisibility(2,true);
         }
         Sfx.PlaySound("ClickSnd");
      }
      
      private function onDefenseButtonClick(param1:MouseEvent) : void
      {
         if(this._currentMenuShown != "Defense")
         {
            this.ShowActionsMenu("Defense");
            this._itemsMenu.visible = false;
            this._aliensMenu.visible = false;
            this.SetStatsVisibility(1,true);
            this.SetStatsVisibility(2,false);
            this.SetSwapsVisibility(1,false);
            this.SetSwapsVisibility(2,false);
         }
         else
         {
            this.SetAllPlayerOptionsToIdle();
            this._itemsMenu.visible = false;
            this._activeMenu.gotoAndPlay("out");
            this._shadow.gotoAndPlay("out");
            this._aliensMenu.visible = false;
            this.SetStatsVisibility(1,false);
            this.SetStatsVisibility(2,false);
            this.SetSwapsVisibility(1,true);
            this.SetSwapsVisibility(2,true);
            this._currentMenuShown = "";
            this._menuHider.visible = false;
         }
         Sfx.PlaySound("ClickSnd");
      }
      
      private function onItemsButtonClick(param1:MouseEvent) : void
      {
         if(this._currentMenuShown != "item")
         {
            this.ShowItemsMenu();
            this._aliensMenu.visible = false;
            this._attackMenuMc.visible = false;
            this._defenseMenuMc.visible = false;
            this.SetStatsVisibility(1,true);
            this.SetStatsVisibility(2,false);
            this.SetSwapsVisibility(1,false);
            this.SetSwapsVisibility(2,false);
         }
         else
         {
            this.SetAllPlayerOptionsToIdle();
            this._itemsMenu.gotoAndPlay("out");
            this._shadow.gotoAndPlay("out");
            this._attackMenuMc.visible = false;
            this._attackMenuMc.visible = false;
            this._defenseMenuMc.visible = false;
            this.SetStatsVisibility(1,false);
            this.SetStatsVisibility(2,false);
            this.SetSwapsVisibility(1,true);
            this.SetSwapsVisibility(2,true);
            this._currentMenuShown = "";
            this._menuHider.visible = false;
         }
         Sfx.PlaySound("ClickSnd");
      }
      
      private function ShowActionsMenu(param1:String) : void
      {
         var _loc2_:MovieClip = null;
         var _loc3_:Alien = null;
         var _loc4_:int = 0;
         this._currentMenuShown = param1;
         this._menuHider.visible = true;
         this._attackMenuMc.visible = false;
         this._defenseMenuMc.visible = false;
         _loc3_ = this._battle.GetPlayerAlien(1);
         if(param1 == "Attack")
         {
            this._activeMenu = this._attackMenuMc;
            this._currentMenuSkills = _loc3_.SearchSkillsByType(Skill.ATTACK);
            this._attackButtonState = "idleselected";
            if(this._defenseButtonState != "blocked")
            {
               this._defenseButtonState = "idlenotselected";
            }
            this._itemButtonState = "idlenotselected";
            MovieClip(this._actionsButtonsMc.getChildByName("attack_btn")).gotoAndStop(this._attackButtonState);
            MovieClip(this._actionsButtonsMc.getChildByName("defend_btn")).gotoAndStop(this._defenseButtonState);
            MovieClip(this._actionsButtonsMc.getChildByName("item_btn")).gotoAndStop(this._itemButtonState);
         }
         else
         {
            this._activeMenu = this._defenseMenuMc;
            this._currentMenuSkills = _loc3_.SearchSkillsByType(Skill.DEFENSE);
            if(this._attackButtonState != "blocked")
            {
               this._attackButtonState = "idlenotselected";
            }
            this._defenseButtonState = "idleselected";
            this._itemButtonState = "idlenotselected";
            MovieClip(this._actionsButtonsMc.getChildByName("attack_btn")).gotoAndStop(this._attackButtonState);
            MovieClip(this._actionsButtonsMc.getChildByName("defend_btn")).gotoAndStop(this._defenseButtonState);
            MovieClip(this._actionsButtonsMc.getChildByName("item_btn")).gotoAndStop(this._itemButtonState);
         }
         _loc4_ = 1;
         while(_loc4_ <= 4)
         {
            _loc2_ = MovieClip(MovieClip(this._activeMenu.getChildByName("option" + _loc4_)).getChildByName("base"));
            if(_loc4_ <= this._currentMenuSkills.length)
            {
               MovieClip(_loc2_.getChildByName("icon_container")).gotoAndStop(_loc3_.id + param1 + _loc4_);
               if(this._currentMenuSkills[_loc4_ - 1].mp_cost <= _loc3_.currentMp)
               {
                  _loc2_.gotoAndStop(param1.toLowerCase());
                  MovieClip(MovieClip(this._activeMenu.getChildByName("option" + _loc4_)).getChildByName("hitArea_mc")).visible = true;
               }
               else
               {
                  _loc2_.gotoAndStop(param1.toLowerCase() + "nomp");
                  MovieClip(MovieClip(this._activeMenu.getChildByName("option" + _loc4_)).getChildByName("hitArea_mc")).visible = false;
               }
               MovieClip(_loc2_.getChildByName("icon_container")).gotoAndStop(_loc3_.id + param1 + _loc4_);
               TextField(MovieClip(_loc2_.getChildByName("optionLabel")).getChildByName("optionNameTxt")).text = this._currentMenuSkills[_loc4_ - 1].name;
               if(this._currentMenuSkills[_loc4_ - 1].mp_cost > 0)
               {
                  TextField(MovieClip(_loc2_.getChildByName("cost")).getChildByName("value")).text = String(this._currentMenuSkills[_loc4_ - 1].mp_cost);
               }
               else
               {
                  TextField(MovieClip(_loc2_.getChildByName("cost")).getChildByName("value")).text = "--";
               }
            }
            else
            {
               _loc2_.gotoAndStop(param1.toLowerCase() + "empty");
               MovieClip(_loc2_.getChildByName("icon_container")).gotoAndStop("none");
               MovieClip(MovieClip(this._activeMenu.getChildByName("option" + _loc4_)).getChildByName("hitArea_mc")).visible = false;
            }
            _loc4_++;
         }
         this._activeMenu.visible = true;
         this._activeMenu.gotoAndPlay("in");
         Sfx.PlaySound("MenuFadeIn");
         if(!this._shadow.visible)
         {
            this._shadow.visible = true;
            this._shadow.gotoAndPlay("in");
         }
      }
      
      private function ShowItemsMenu() : void
      {
         this._currentMenuShown = "item";
         this._menuHider.visible = true;
         this._playerInventoryItems = this._battle.GetPlayer().inventory.items;
         this.FiltrateItemsWithoutCharges();
         this._playerInventoryIndexOffset = 0;
         this.UpdateItemsScroll();
         this._activeMenu = this._itemsMenu;
         this._itemsMenu.visible = true;
         this._itemsMenu.gotoAndPlay("in");
         if(this._attackButtonState != "blocked")
         {
            this._attackButtonState = "idlenotselected";
         }
         if(this._defenseButtonState != "blocked")
         {
            this._defenseButtonState = "idlenotselected";
         }
         this._itemButtonState = "idleselected";
         MovieClip(this._actionsButtonsMc.getChildByName("attack_btn")).gotoAndStop(this._attackButtonState);
         MovieClip(this._actionsButtonsMc.getChildByName("defend_btn")).gotoAndStop(this._defenseButtonState);
         MovieClip(this._actionsButtonsMc.getChildByName("item_btn")).gotoAndStop(this._itemButtonState);
         Sfx.PlaySound("MenuFadeIn");
         if(!this._shadow.visible)
         {
            this._shadow.visible = true;
            this._shadow.gotoAndPlay("in");
         }
      }
      
      private function FiltrateItemsWithoutCharges() : void
      {
         var _loc1_:int = 0;
         var _loc2_:Vector.<Item> = null;
         _loc2_ = new Vector.<Item>();
         _loc1_ = 0;
         while(_loc1_ < this._playerInventoryItems.length)
         {
            if(this._playerInventoryItems[_loc1_].charges > 0)
            {
               _loc2_.push(this._playerInventoryItems[_loc1_]);
            }
            _loc1_++;
         }
         this._playerInventoryItems = _loc2_;
      }
      
      private function UpdateItemsScroll() : void
      {
         var _loc1_:MovieClip = null;
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         if(this._playerInventoryIndexOffset + 4 >= this._playerInventoryItems.length)
         {
            this._playerInventoryIndexOffset = this._playerInventoryItems.length - 4;
         }
         if(this._playerInventoryIndexOffset < 0)
         {
            this._playerInventoryIndexOffset = 0;
         }
         _loc2_ = 1;
         while(_loc2_ <= 4)
         {
            _loc1_ = MovieClip(MovieClip(this._itemsMenu.getChildByName("option" + _loc2_)).getChildByName("base"));
            _loc3_ = this._playerInventoryIndexOffset + _loc2_ - 1;
            if(_loc3_ < this._playerInventoryItems.length)
            {
               MovieClip(_loc1_.getChildByName("icon_container")).gotoAndStop(this._playerInventoryItems[_loc3_].id);
               if(this._battle.CanItemBeUsed(this._playerInventoryItems[_loc3_].id))
               {
                  _loc1_.gotoAndStop("item");
                  MovieClip(MovieClip(this._itemsMenu.getChildByName("option" + _loc2_)).getChildByName("hitArea_mc")).visible = true;
               }
               else
               {
                  _loc1_.gotoAndStop("unavailable");
                  MovieClip(MovieClip(this._itemsMenu.getChildByName("option" + _loc2_)).getChildByName("hitArea_mc")).visible = false;
               }
               MovieClip(_loc1_.getChildByName("icon_container")).gotoAndStop(this._playerInventoryItems[_loc3_].id);
               TextField(MovieClip(_loc1_.getChildByName("optionLabel")).getChildByName("optionNameTxt")).text = this._playerInventoryItems[_loc3_].name;
               TextField(MovieClip(_loc1_.getChildByName("left")).getChildByName("value")).text = String(this._playerInventoryItems[_loc3_].charges);
            }
            else
            {
               _loc1_.gotoAndStop("empty");
               MovieClip(_loc1_.getChildByName("icon_container")).gotoAndStop("none");
               MovieClip(MovieClip(this._itemsMenu.getChildByName("option" + _loc2_)).getChildByName("hitArea_mc")).visible = false;
            }
            _loc2_++;
         }
         if(this._playerInventoryIndexOffset > 0)
         {
            MovieClip(MovieClip(this._itemsMenu.getChildByName("upBtn")).getChildByName("base")).gotoAndStop("on");
            MovieClip(MovieClip(this._itemsMenu.getChildByName("upBtn")).getChildByName("hitArea_mc")).buttonMode = true;
            MovieClip(MovieClip(this._itemsMenu.getChildByName("upBtn")).getChildByName("hitArea_mc")).visible = true;
         }
         else
         {
            MovieClip(MovieClip(this._itemsMenu.getChildByName("upBtn")).getChildByName("base")).gotoAndStop("off");
            MovieClip(MovieClip(this._itemsMenu.getChildByName("upBtn")).getChildByName("hitArea_mc")).buttonMode = false;
            MovieClip(MovieClip(this._itemsMenu.getChildByName("upBtn")).getChildByName("hitArea_mc")).visible = false;
         }
         if(this._playerInventoryIndexOffset + 4 < this._playerInventoryItems.length)
         {
            MovieClip(MovieClip(this._itemsMenu.getChildByName("downBtn")).getChildByName("hitArea_mc")).visible = true;
            MovieClip(MovieClip(this._itemsMenu.getChildByName("downBtn")).getChildByName("hitArea_mc")).buttonMode = true;
            MovieClip(MovieClip(this._itemsMenu.getChildByName("downBtn")).getChildByName("base")).gotoAndStop("on");
         }
         else
         {
            MovieClip(MovieClip(this._itemsMenu.getChildByName("downBtn")).getChildByName("hitArea_mc")).visible = false;
            MovieClip(MovieClip(this._itemsMenu.getChildByName("downBtn")).getChildByName("hitArea_mc")).buttonMode = false;
            MovieClip(MovieClip(this._itemsMenu.getChildByName("downBtn")).getChildByName("base")).gotoAndStop("off");
         }
      }
      
      private function InitializeSwapButtons() : void
      {
         var _loc1_:MovieClip = null;
         var _loc2_:int = 0;
         var _loc3_:MovieClip = null;
         var _loc4_:MovieClip = null;
         _loc1_ = this._player1AlienSwapMc;
         _loc2_ = 0;
         while(_loc2_ < 3)
         {
            _loc4_ = MovieClip(_loc1_.getChildByName("alien" + (_loc2_ + 1)));
            _loc4_.visible = true;
            MovieClip(_loc1_.getChildByName("alien" + (_loc2_ + 1) + "Info")).visible = false;
            _loc3_ = MovieClip(_loc4_.getChildByName("hitArea_mc"));
            _loc3_.visible = true;
            _loc3_.buttonMode = true;
            _loc3_.addEventListener(MouseEvent.CLICK,this.onSwapButtonClick);
            _loc3_.addEventListener(MouseEvent.MOUSE_OVER,this.onSwapButtonRollOver);
            _loc3_.addEventListener(MouseEvent.MOUSE_OUT,this.onSwapButtonRollOut);
            _loc2_++;
         }
         _loc1_ = this._player2AlienSwapMc;
         _loc2_ = 0;
         while(_loc2_ < 3)
         {
            _loc4_ = MovieClip(_loc1_.getChildByName("alien" + (_loc2_ + 1)));
            _loc4_.visible = true;
            MovieClip(_loc1_.getChildByName("alien" + (_loc2_ + 1) + "Info")).visible = false;
            _loc3_ = MovieClip(_loc4_.getChildByName("hitArea_mc"));
            _loc3_.visible = true;
            _loc3_.buttonMode = true;
            _loc3_.addEventListener(MouseEvent.MOUSE_OVER,this.onSwapButtonRollOver);
            _loc3_.addEventListener(MouseEvent.MOUSE_OUT,this.onSwapButtonRollOut);
            _loc2_++;
         }
      }
      
      private function onSwapButtonRollOver(param1:MouseEvent) : void
      {
         var _loc2_:MovieClip = null;
         var _loc3_:MovieClip = null;
         _loc2_ = MovieClip(param1.target.parent.parent);
         _loc2_.getChildByName(param1.target.parent.name + "Info").visible = true;
         _loc3_ = MovieClip(MovieClip(_loc2_.getChildByName(param1.target.parent.name + "Info")).getChildByName("container_mc"));
         Sfx.StopSound("RollOverSnd");
         Sfx.PlaySound("RollOverSnd");
         if(_loc2_ == this._player1AlienSwapMc)
         {
            _loc3_.x = -74;
            TweenLite.to(_loc3_,0.5,{"x":7.8});
         }
         else
         {
            _loc3_.x = 81.8;
            TweenLite.to(_loc3_,0.5,{"x":7.8});
         }
      }
      
      private function onSwapButtonRollOut(param1:MouseEvent) : void
      {
         var _loc2_:MovieClip = null;
         var _loc3_:MovieClip = null;
         var _loc4_:Number = NaN;
         _loc2_ = MovieClip(param1.target.parent.parent);
         _loc2_.getChildByName(param1.target.parent.name + "Info").visible = true;
         _loc3_ = MovieClip(MovieClip(_loc2_.getChildByName(param1.target.parent.name + "Info")).getChildByName("container_mc"));
         if(_loc2_ == this._player1AlienSwapMc)
         {
            _loc4_ = Math.abs(-80 - _loc3_.x) / 100 * 0.4;
            TweenLite.to(_loc3_,_loc4_,{"x":-80});
         }
         else
         {
            _loc4_ = Math.abs(97.8 - _loc3_.x) / 100 * 0.4;
            TweenLite.to(_loc3_,_loc4_,{"x":97.8});
         }
      }
      
      private function onSwapButtonClick(param1:MouseEvent) : void
      {
         var _loc2_:Alien = null;
         var _loc3_:Vector.<Alien> = null;
         var _loc4_:Alien = null;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         var _loc8_:Boolean = false;
         _loc2_ = this._battle.GetPlayerAlien(1);
         if(!_loc2_.SearchEffect(EffectsFactory.TRAPPED))
         {
            _loc5_ = int(param1.target.parent.name.substr(5,1)) - 1;
            _loc3_ = this._battle.GetPlayerAliens(1);
            _loc8_ = true;
            _loc6_ = 0;
            _loc7_ = 0;
            while(_loc8_ && _loc6_ <= _loc5_)
            {
               if(_loc7_ < _loc3_.length)
               {
                  _loc4_ = _loc3_[_loc7_];
                  if(_loc4_ == _loc2_)
                  {
                     _loc7_++;
                     _loc4_ = _loc3_[_loc7_];
                  }
               }
               _loc6_++;
               _loc7_++;
            }
            this._attackMenuMc.visible = false;
            this._actionsButtonsMc.visible = false;
            this.SetStatsVisibility(1,false);
            this.SetStatsVisibility(2,false);
            this._battle.SwapAlien(1,_loc7_ - 1);
            this._currentMenuShown = "";
            Sfx.PlaySound("ClickSnd");
         }
      }
      
      public function HideAll() : void
      {
         this._attackMenuMc.visible = false;
         this._defenseMenuMc.visible = false;
         this._actionsButtonsMc.visible = false;
         this._itemsMenu.visible = false;
         this._aliensMenu.visible = false;
         this._player1AlienInfoMc.visible = false;
         this._player2AlienInfoMc.visible = false;
         this._shadow.visible = false;
         this._shadow.gotoAndStop("idle");
         this.SetStatsVisibility(1,false,true);
         this.SetStatsVisibility(2,false,true);
         this.SetSwapsVisibility(1,false,true);
         this.SetSwapsVisibility(2,false,true);
         this.HideStatsIndicators(1);
         this.HideStatsIndicators(2);
      }
      
      public function BattleIntro() : void
      {
         this.SetUpAlienInfo(1);
         this.SetUpAlienInfo(2);
         this.UpdateSwapAliens(1);
         this.UpdateSwapAliens(2);
         this._player1AlienInfoMc.visible = true;
         this._player2AlienInfoMc.visible = true;
      }
      
      public function SetUpAlienInfo(param1:int) : void
      {
         var _loc2_:Alien = null;
         var _loc3_:MovieClip = null;
         var _loc4_:MovieClip = null;
         _loc2_ = this._battle.GetPlayerAlien(param1);
         if(param1 == 1)
         {
            _loc3_ = this._player1AlienInfoMc;
            _loc4_ = MovieClip(this._player1AlienStatsMc.getChildByName("stats"));
         }
         else
         {
            _loc3_ = this._player2AlienInfoMc;
            _loc4_ = MovieClip(this._player2AlienStatsMc.getChildByName("stats"));
         }
         MovieClip(_loc3_.getChildByName("avatarContainer")).gotoAndStop(_loc2_.id);
         TextField(MovieClip(_loc3_.getChildByName("alienName")).getChildByName("alienName_txt")).text = _loc2_.name;
         TextField(MovieClip(_loc3_.getChildByName("levelInfo")).getChildByName("levelNumber")).text = String(_loc2_.level);
         this.UpdateBasicStatBar(_loc2_.hp,_loc2_.currentHp,MovieClip(_loc3_.getChildByName("hp_value")),MovieClip(_loc3_.getChildByName("hp_bar")));
         this.UpdateBasicStatBar(_loc2_.mp,_loc2_.currentMp,MovieClip(_loc3_.getChildByName("mp_value")),MovieClip(_loc3_.getChildByName("mp_bar")));
         this.UpdateStatBar(_loc2_.alienInfo.maxStr,_loc2_.totalStrength,MovieClip(_loc4_.getChildByName("str_value")),MovieClip(_loc4_.getChildByName("strBar")));
         this.UpdateStatBar(_loc2_.alienInfo.maxDef,_loc2_.totalDefense,MovieClip(_loc4_.getChildByName("def_value")),MovieClip(_loc4_.getChildByName("defBar")));
         this.UpdateStatBar(_loc2_.alienInfo.maxAgl,_loc2_.totalAgility,MovieClip(_loc4_.getChildByName("agl_value")),MovieClip(_loc4_.getChildByName("aglBar")));
      }
      
      public function SetSwapsVisibility(param1:int, param2:Boolean, param3:Boolean = false) : void
      {
         var _loc4_:MovieClip = null;
         if(param1 == 1)
         {
            if(this._p1SwapsVisible == param2)
            {
               return;
            }
            this._p1SwapsVisible = param2;
            _loc4_ = this._player1AlienSwapMc;
            TweenLite.killTweensOf(_loc4_);
            if(param3)
            {
               if(this._p1SwapsVisible)
               {
                  _loc4_.x = this._p1SwapsVisibleX;
               }
               else
               {
                  _loc4_.x = this._p1SwapsHiddenX;
               }
            }
            else if(this._p1SwapsVisible)
            {
               TweenLite.to(_loc4_,0.5,{"x":this._p1SwapsVisibleX});
            }
            else
            {
               TweenLite.to(_loc4_,0.5,{"x":this._p1SwapsHiddenX});
            }
         }
         else
         {
            if(this._p2SwapsVisible == param2)
            {
               return;
            }
            this._p2SwapsVisible = param2;
            _loc4_ = this._player2AlienSwapMc;
            TweenLite.killTweensOf(_loc4_);
            if(param3)
            {
               if(this._p2SwapsVisible)
               {
                  _loc4_.x = this._p2SwapsVisibleX;
               }
               else
               {
                  _loc4_.x = this._p2SwapsHiddenX;
               }
            }
            else if(this._p2SwapsVisible)
            {
               TweenLite.to(_loc4_,0.5,{"x":this._p2SwapsVisibleX});
            }
            else
            {
               TweenLite.to(_loc4_,0.5,{"x":this._p2SwapsHiddenX});
            }
         }
      }
      
      public function SetStatsVisibility(param1:int, param2:Boolean, param3:Boolean = false) : void
      {
         var _loc4_:DisplayObject = null;
         if(param1 == 1)
         {
            if(this._p1StatsVisible == param2)
            {
               return;
            }
            this._p1StatsVisible = param2;
            _loc4_ = this._player1AlienStatsMc.getChildByName("stats");
            TweenLite.killTweensOf(_loc4_);
            if(param3)
            {
               if(this._p1StatsVisible)
               {
                  _loc4_.x = this._p1StatsVisibleX;
               }
               else
               {
                  _loc4_.x = this._p1StatsHiddenX;
               }
            }
            else if(this._p1StatsVisible)
            {
               TweenLite.to(_loc4_,0.5,{"x":this._p1StatsVisibleX});
            }
            else
            {
               TweenLite.to(_loc4_,0.5,{"x":this._p1StatsHiddenX});
            }
         }
         else
         {
            if(this._p2StatsVisible == param2)
            {
               return;
            }
            this._p2StatsVisible = param2;
            _loc4_ = this._player2AlienStatsMc.getChildByName("stats");
            TweenLite.killTweensOf(_loc4_);
            if(param3)
            {
               if(this._p2StatsVisible)
               {
                  _loc4_.x = this._p2StatsVisibleX;
               }
               else
               {
                  _loc4_.x = this._p2StatsHiddenX;
               }
            }
            else if(this._p2StatsVisible)
            {
               TweenLite.to(_loc4_,0.5,{"x":this._p2StatsVisibleX});
            }
            else
            {
               TweenLite.to(_loc4_,0.5,{"x":this._p2StatsHiddenX});
            }
         }
         this.HideStatsIndicators(param1);
      }
      
      private function HideStatsIndicators(param1:int) : void
      {
         var _loc2_:MovieClip = null;
         if(param1 == 1)
         {
            MovieClip(this._player1AlienStatsMc.getChildByName("hpIndicator")).visible = false;
            MovieClip(this._player1AlienStatsMc.getChildByName("mpIndicator")).visible = false;
            _loc2_ = MovieClip(this._player1AlienStatsMc.getChildByName("stats"));
            MovieClip(_loc2_.getChildByName("strIndicator")).visible = false;
            MovieClip(_loc2_.getChildByName("defIndicator")).visible = false;
            MovieClip(_loc2_.getChildByName("aglIndicator")).visible = false;
         }
         else
         {
            MovieClip(this._player2AlienStatsMc.getChildByName("hpIndicator")).visible = false;
            MovieClip(this._player2AlienStatsMc.getChildByName("mpIndicator")).visible = false;
            _loc2_ = MovieClip(this._player2AlienStatsMc.getChildByName("stats"));
            MovieClip(_loc2_.getChildByName("strIndicator")).visible = false;
            MovieClip(_loc2_.getChildByName("defIndicator")).visible = false;
            MovieClip(_loc2_.getChildByName("aglIndicator")).visible = false;
         }
      }
      
      private function UpdateBasicStatBar(param1:int, param2:int, param3:MovieClip, param4:MovieClip, param5:Boolean = false, param6:Function = null) : void
      {
         var _loc7_:int = 0;
         if(!param5)
         {
            TextField(param3.getChildByName("current")).text = String(param2);
            TextField(param3.getChildByName("max")).text = String(param1);
            param4.gotoAndStop(Math.ceil(param2 / param1 * 100) + 1);
         }
         else
         {
            TextField(param3.getChildByName("current")).text = String(param2);
            TextField(param3.getChildByName("max")).text = String(param1);
            _loc7_ = Math.ceil(param2 / param1 * 100) + 1;
            if(_loc7_ != param4.currentFrame)
            {
               if(_loc7_ > param4.currentFrame)
               {
                  Sfx.PlaySound("BarUpSnd",false);
               }
               else
               {
                  Sfx.PlaySound("BarDownSnd",false);
               }
               TweenLite.to(param4,0.5,{
                  "frame":_loc7_,
                  "ease":Linear.easeNone,
                  "onComplete":param6
               });
            }
            else if(param6 != null)
            {
               param6();
            }
         }
      }
      
      private function UpdateStatBar(param1:int, param2:int, param3:MovieClip, param4:MovieClip, param5:Boolean = false, param6:Function = null) : void
      {
         var _loc7_:int = 0;
         if(!param5)
         {
            TextField(param3.getChildByName("current")).text = String(param2);
            TextField(param3.getChildByName("max")).text = String(param1);
            param4.gotoAndStop(Math.ceil(param2 / param1 * 100) + 1);
         }
         else
         {
            TextField(param3.getChildByName("current")).text = String(param2);
            TextField(param3.getChildByName("max")).text = String(param1);
            _loc7_ = Math.ceil(param2 / param1 * 100) + 1;
            if(_loc7_ > 102)
            {
               _loc7_ = 102;
            }
            if(_loc7_ != param4.currentFrame)
            {
               if(_loc7_ > param4.currentFrame)
               {
                  Sfx.PlaySound("BarUpSnd",false);
               }
               else
               {
                  Sfx.PlaySound("BarDownSnd",false);
               }
               TweenLite.to(param4,1.5 * (Math.abs(_loc7_ - param4.currentFrame) / 100),{
                  "frame":_loc7_,
                  "ease":Linear.easeNone,
                  "onComplete":param6
               });
            }
            else if(param6 != null)
            {
               param6();
            }
         }
      }
      
      public function ShowActionsButtons() : void
      {
         this._actionsButtonsMc.visible = true;
         if(this._actionsButtonsMc.currentLabel != "idle")
         {
            Sfx.PlaySound("ActionButtonsIn");
            this._actionsButtonsMc.gotoAndPlay("in");
            this.SetAllPlayerOptionsToIdle();
         }
      }
      
      public function get effectsDisplayer() : EffectsDisplayer
      {
         return this._effectsDisplayer;
      }
      
      public function get skillDisplayer() : SkillDisplayer
      {
         return this._skillDisplayer;
      }
      
      public function get view() : MovieClip
      {
         return this._view;
      }
      
      public function GetEffectsHUD(param1:int) : EffectsHUD
      {
         if(param1 == 1)
         {
            return this._effectsHUDPlayer1;
         }
         return this._effectsHUDPlayer2;
      }
      
      public function PrimaryStatsChange(param1:AlienInfo, param2:AlienInfo, param3:Function = null) : void
      {
         this._animationsActive = 6;
         this._onStatsUpdateComplete = param3;
         this.UpdatePrimaryStats(1,param1);
         this.UpdatePrimaryStats(2,param2);
      }
      
      public function PrimaryStatsChangeByItem(param1:int, param2:AlienInfo, param3:Boolean, param4:Function = null) : void
      {
         this._onStatsUpdateComplete = param4;
         if(param3)
         {
            this._animationsActive = 3;
            this.UpdatePrimaryStats(param1,param2);
         }
         else
         {
            this._animationsActive = 2;
            this.UpdatePrimaryStatsOnMenu(param1,param2);
         }
      }
      
      private function UpdatePrimaryStats(param1:int, param2:AlienInfo) : void
      {
         var _loc3_:Alien = null;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         _loc3_ = this._battle.GetPlayerAlienByID(param1,param2.alienID);
         _loc4_ = _loc3_.currentHp - param2.current_hp;
         _loc5_ = _loc3_.currentMp - param2.current_mp;
         if(_loc4_ != 0 || _loc5_ != 0)
         {
            this._effectsDisplayer.ShowPrimaryStatsChange(param1,_loc4_,_loc5_,this.onAnimationComplete);
            if(_loc4_ != 0)
            {
               this.AnimateHPBar(param1,this.onAnimationComplete);
            }
            else
            {
               --this._animationsActive;
            }
            if(_loc5_ != 0)
            {
               this.AnimateMPBar(param1,this.onAnimationComplete);
            }
            else
            {
               --this._animationsActive;
            }
         }
         else
         {
            this._animationsActive -= 3;
            if(this._animationsActive == 0)
            {
               if(this._onStatsUpdateComplete != null)
               {
                  this._onStatsUpdateComplete();
               }
            }
         }
      }
      
      private function UpdatePrimaryStatsOnMenu(param1:int, param2:AlienInfo) : void
      {
         var _loc3_:Alien = null;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:MovieClip = null;
         _loc3_ = this._battle.GetPlayerAlienByID(param1,param2.alienID);
         _loc4_ = _loc3_.currentHp - param2.current_hp;
         _loc5_ = _loc3_.currentMp - param2.current_mp;
         if(_loc4_ != 0 || _loc5_ != 0)
         {
            _loc6_ = MovieClip(MovieClip(this._aliensMenu.getChildByName("option" + (this._alienSelectedIndex + 1))).getChildByName("base"));
            if(_loc4_ != 0)
            {
               this.UpdateBasicStatBar(_loc3_.hp,_loc3_.currentHp,MovieClip(_loc6_.getChildByName("hp_value")),MovieClip(_loc6_.getChildByName("hp_bar")),true,this.onAnimationComplete);
            }
            else
            {
               --this._animationsActive;
            }
            if(_loc5_ != 0)
            {
               this.UpdateBasicStatBar(_loc3_.mp,_loc3_.currentMp,MovieClip(_loc6_.getChildByName("mp_value")),MovieClip(_loc6_.getChildByName("mp_bar")),true,this.onAnimationComplete);
            }
            else
            {
               --this._animationsActive;
            }
         }
         else
         {
            this._animationsActive -= 2;
            if(this._animationsActive == 0)
            {
               if(this._onStatsUpdateComplete != null)
               {
                  this._onStatsUpdateComplete();
               }
            }
         }
      }
      
      public function SecondaryStatsChange(param1:AlienInfo, param2:AlienInfo, param3:Function = null) : void
      {
         var _loc4_:Alien = null;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         var _loc8_:int = 0;
         var _loc9_:int = 0;
         var _loc10_:int = 0;
         this._animationsActive = 7;
         this._onStatsUpdateComplete = param3;
         _loc4_ = this._battle.GetPlayerAlienByID(1,param1.alienID);
         _loc5_ = _loc4_.totalStrength - param1.strength;
         _loc6_ = _loc4_.totalDefense - param1.defense;
         _loc7_ = _loc4_.totalAgility - param1.agility;
         _loc4_ = this._battle.GetPlayerAlienByID(2,param2.alienID);
         _loc8_ = _loc4_.totalStrength - param2.strength;
         _loc9_ = _loc4_.totalDefense - param2.defense;
         _loc10_ = _loc4_.totalAgility - param2.agility;
         if(_loc5_ != 0 || _loc6_ != 0 || _loc7_ != 0 || _loc8_ != 0 || _loc9_ != 0 || _loc10_ != 0)
         {
            this.SetStatsVisibility(1,_loc5_ != 0 || _loc6_ != 0 || _loc7_ != 0);
            this.SetStatsVisibility(2,_loc8_ != 0 || _loc9_ != 0 || _loc10_ != 0);
            this._effectsDisplayer.ShowStatsChange(_loc5_,_loc6_,_loc7_,_loc8_,_loc9_,_loc10_,this.onAnimationComplete);
            if(_loc5_ != 0)
            {
               this.AnimateStatBar(1,"str",_loc5_,this.onAnimationComplete);
            }
            else
            {
               --this._animationsActive;
            }
            if(_loc6_ != 0)
            {
               this.AnimateStatBar(1,"def",_loc6_,this.onAnimationComplete);
            }
            else
            {
               --this._animationsActive;
            }
            if(_loc7_ != 0)
            {
               this.AnimateStatBar(1,"agl",_loc7_,this.onAnimationComplete);
            }
            else
            {
               --this._animationsActive;
            }
            if(_loc8_ != 0)
            {
               this.AnimateStatBar(2,"str",_loc8_,this.onAnimationComplete);
            }
            else
            {
               --this._animationsActive;
            }
            if(_loc9_ != 0)
            {
               this.AnimateStatBar(2,"def",_loc9_,this.onAnimationComplete);
            }
            else
            {
               --this._animationsActive;
            }
            if(_loc10_ != 0)
            {
               this.AnimateStatBar(2,"agl",_loc10_,this.onAnimationComplete);
            }
            else
            {
               --this._animationsActive;
            }
            if(this._animationsActive == 0)
            {
               if(this._onStatsUpdateComplete != null)
               {
                  this._onStatsUpdateComplete(false);
               }
            }
         }
         else
         {
            this._animationsActive = 0;
            if(this._onStatsUpdateComplete != null)
            {
               this._onStatsUpdateComplete(false);
            }
         }
      }
      
      public function SecondaryStatsChangeByItem(param1:int, param2:AlienInfo, param3:Boolean, param4:Function = null) : void
      {
         var _loc5_:Alien = null;
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         var _loc8_:int = 0;
         this._animationsActive = 3;
         this._onStatsUpdateComplete = param4;
         _loc5_ = this._battle.GetPlayerAlienByID(param1,param2.alienID);
         _loc6_ = _loc5_.totalStrength - param2.strength;
         _loc7_ = _loc5_.totalDefense - param2.defense;
         _loc8_ = _loc5_.totalAgility - param2.agility;
         if(_loc6_ != 0 || _loc7_ != 0 || _loc8_ != 0)
         {
            if(param1 == 1)
            {
               this.SetStatsVisibility(1,_loc6_ != 0 || _loc7_ != 0 || _loc8_ != 0);
               this.SetSwapsVisibility(1,!(_loc6_ != 0 || _loc7_ != 0 || _loc8_ != 0));
               if(param3)
               {
                  ++this._animationsActive;
                  this._effectsDisplayer.ShowStatsChange(_loc6_,_loc7_,_loc8_,0,0,0,this.onAnimationComplete);
               }
            }
            else
            {
               this.SetStatsVisibility(2,_loc6_ != 0 || _loc7_ != 0 || _loc8_ != 0);
               this.SetSwapsVisibility(2,!(_loc6_ != 0 || _loc7_ != 0 || _loc8_ != 0));
               if(param3)
               {
                  ++this._animationsActive;
                  this._effectsDisplayer.ShowStatsChange(0,0,0,_loc6_,_loc7_,_loc8_,this.onAnimationComplete);
               }
            }
            if(_loc6_ != 0)
            {
               this.AnimateStatBar(param1,"str",_loc6_,this.onAnimationComplete,_loc5_);
            }
            else
            {
               --this._animationsActive;
            }
            if(_loc7_ != 0)
            {
               this.AnimateStatBar(param1,"def",_loc7_,this.onAnimationComplete,_loc5_);
            }
            else
            {
               --this._animationsActive;
            }
            if(_loc8_ != 0)
            {
               this.AnimateStatBar(param1,"agl",_loc8_,this.onAnimationComplete,_loc5_);
            }
            else
            {
               --this._animationsActive;
            }
            if(this._animationsActive == 0)
            {
               if(this._onStatsUpdateComplete != null)
               {
                  this._onStatsUpdateComplete(false);
               }
            }
         }
         else
         {
            this._animationsActive = 0;
            if(this._onStatsUpdateComplete != null)
            {
               this._onStatsUpdateComplete(false);
            }
         }
      }
      
      public function AnimateHPBar(param1:int, param2:Function = null) : void
      {
         var _loc3_:Alien = null;
         var _loc4_:MovieClip = null;
         if(param1 == 1)
         {
            _loc4_ = this._player1AlienInfoMc;
         }
         else
         {
            _loc4_ = this._player2AlienInfoMc;
         }
         _loc3_ = this._battle.GetPlayerAlien(param1);
         this.UpdateBasicStatBar(_loc3_.hp,_loc3_.currentHp,MovieClip(_loc4_.getChildByName("hp_value")),MovieClip(_loc4_.getChildByName("hp_bar")),true,param2);
      }
      
      public function AnimateMPBar(param1:int, param2:Function = null, param3:Boolean = true) : void
      {
         var _loc4_:Alien = null;
         var _loc5_:MovieClip = null;
         if(param1 == 1)
         {
            _loc5_ = this._player1AlienInfoMc;
         }
         else
         {
            _loc5_ = this._player2AlienInfoMc;
         }
         _loc4_ = this._battle.GetPlayerAlien(param1);
         this.UpdateBasicStatBar(_loc4_.mp,_loc4_.currentMp,MovieClip(_loc5_.getChildByName("mp_value")),MovieClip(_loc5_.getChildByName("mp_bar")),true,param2);
      }
      
      public function AnimateStatBar(param1:int, param2:String, param3:int, param4:Function = null, param5:Alien = null) : void
      {
         var _loc6_:Alien = null;
         var _loc7_:MovieClip = null;
         var _loc8_:MovieClip = null;
         if(param5 == null)
         {
            _loc6_ = this._battle.GetPlayerAlien(param1);
         }
         else
         {
            _loc6_ = param5;
         }
         if(param1 == 1)
         {
            _loc7_ = MovieClip(this._player1AlienStatsMc.getChildByName("stats"));
         }
         else
         {
            _loc7_ = MovieClip(this._player2AlienStatsMc.getChildByName("stats"));
         }
         _loc8_ = MovieClip(_loc7_.getChildByName(param2 + "FxMc"));
         if(_loc8_ != null)
         {
            if(param3 > 0)
            {
               _loc8_.gotoAndStop("good");
            }
            else
            {
               _loc8_.gotoAndStop("bad");
            }
         }
         if(param2 == "str")
         {
            this.UpdateStatBar(_loc6_.alienInfo.maxStr,_loc6_.totalStrength,MovieClip(_loc7_.getChildByName("str_value")),MovieClip(_loc7_.getChildByName("strBar")),true,param4);
         }
         else if(param2 == "def")
         {
            this.UpdateStatBar(_loc6_.alienInfo.maxDef,_loc6_.totalDefense,MovieClip(_loc7_.getChildByName("def_value")),MovieClip(_loc7_.getChildByName("defBar")),true,param4);
         }
         else if(param2 == "agl")
         {
            this.UpdateStatBar(_loc6_.alienInfo.maxAgl,_loc6_.totalAgility,MovieClip(_loc7_.getChildByName("agl_value")),MovieClip(_loc7_.getChildByName("aglBar")),true,param4);
         }
      }
      
      private function onAnimationComplete() : void
      {
         --this._animationsActive;
         if(this._animationsActive <= 0)
         {
            if(this._onStatsUpdateComplete != null)
            {
               this._onStatsUpdateComplete();
            }
         }
      }
      
      public function UpdateSwapAliens(param1:int) : void
      {
         var _loc2_:Alien = null;
         var _loc3_:Vector.<Alien> = null;
         var _loc4_:Alien = null;
         var _loc5_:MovieClip = null;
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         var _loc8_:MovieClip = null;
         var _loc9_:MovieClip = null;
         var _loc10_:MovieClip = null;
         _loc3_ = this._battle.GetPlayerAliens(param1);
         _loc4_ = this._battle.GetPlayerAlien(param1);
         if(param1 == 1)
         {
            _loc5_ = this._player1AlienSwapMc;
         }
         else
         {
            _loc5_ = this._player2AlienSwapMc;
         }
         _loc7_ = 0;
         _loc5_.getChildByName("aliens_title_mc").visible = _loc3_.length > 1;
         _loc6_ = 0;
         while(_loc6_ < 3)
         {
            _loc9_ = MovieClip(_loc5_.getChildByName("alien" + (_loc6_ + 1)));
            if(_loc7_ < _loc3_.length)
            {
               _loc2_ = _loc3_[_loc7_];
               if(_loc2_ == _loc4_)
               {
                  _loc7_++;
               }
            }
            if(_loc7_ < _loc3_.length)
            {
               _loc2_ = _loc3_[_loc7_];
               _loc9_.visible = true;
               MovieClip(_loc5_.getChildByName("alien" + (_loc6_ + 1) + "Info")).visible = false;
               _loc8_ = MovieClip(_loc9_.getChildByName("hitArea_mc"));
               MovieClip(_loc9_.getChildByName("container_mc")).gotoAndStop(_loc2_.id);
               if(_loc2_.currentHp <= 0)
               {
                  _loc9_.gotoAndStop("defeated");
                  _loc8_.buttonMode = false;
                  _loc9_.getChildByName("altered").visible = false;
               }
               else
               {
                  if(_loc4_.SearchEffect(EffectsFactory.TRAPPED))
                  {
                     _loc9_.gotoAndStop("trapped");
                  }
                  else
                  {
                     _loc9_.gotoAndStop("idle");
                  }
                  _loc9_.getChildByName("altered").visible = _loc2_.isAffectedByEnemyStateEffect();
                  if(param1 == 1)
                  {
                     _loc8_.buttonMode = true;
                  }
               }
               _loc10_ = MovieClip(MovieClip(_loc5_.getChildByName("alien" + (_loc6_ + 1) + "Info")).getChildByName("container_mc"));
               this.UpdateBasicStatBar(_loc2_.hp,_loc2_.currentHp,MovieClip(_loc10_.getChildByName("hp_value")),MovieClip(_loc10_.getChildByName("hp_bar")));
               this.UpdateBasicStatBar(_loc2_.mp,_loc2_.currentMp,MovieClip(_loc10_.getChildByName("mp_value")),MovieClip(_loc10_.getChildByName("mp_bar")));
               _loc7_++;
            }
            else
            {
               _loc9_.visible = false;
               MovieClip(_loc5_.getChildByName("alien" + (_loc6_ + 1) + "Info")).visible = false;
            }
            _loc6_++;
         }
      }
      
      public function UpdateSwapAliensTrapped(param1:int, param2:Boolean) : void
      {
         var _loc3_:MovieClip = null;
         var _loc4_:int = 0;
         var _loc5_:MovieClip = null;
         if(param1 == 1)
         {
            _loc3_ = this._player1AlienSwapMc;
         }
         else
         {
            _loc3_ = this._player2AlienSwapMc;
         }
         _loc4_ = 0;
         while(_loc4_ < 3)
         {
            _loc5_ = MovieClip(_loc3_.getChildByName("alien" + (_loc4_ + 1)));
            if(param2)
            {
               if(_loc5_.currentLabel == "idle")
               {
                  _loc5_.gotoAndStop("trapped");
               }
            }
            else if(_loc5_.currentLabel == "trapped")
            {
               _loc5_.gotoAndStop("idle");
            }
            _loc4_++;
         }
      }
      
      public function UpdateSwapAliensStats(param1:int) : void
      {
         var _loc2_:Alien = null;
         var _loc3_:Vector.<Alien> = null;
         var _loc4_:Alien = null;
         var _loc5_:MovieClip = null;
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         var _loc8_:MovieClip = null;
         _loc3_ = this._battle.GetPlayerAliens(param1);
         _loc4_ = this._battle.GetPlayerAlien(param1);
         if(param1 == 1)
         {
            _loc5_ = this._player1AlienSwapMc;
         }
         else
         {
            _loc5_ = this._player2AlienSwapMc;
         }
         _loc7_ = 0;
         _loc6_ = 0;
         while(_loc6_ < 3)
         {
            _loc8_ = MovieClip(MovieClip(_loc5_.getChildByName("alien" + (_loc6_ + 1) + "Info")).getChildByName("container_mc"));
            if(_loc7_ < _loc3_.length)
            {
               _loc2_ = _loc3_[_loc7_];
               if(_loc2_ == _loc4_)
               {
                  _loc7_++;
               }
            }
            if(_loc7_ < _loc3_.length)
            {
               _loc2_ = _loc3_[_loc7_];
               _loc7_++;
            }
            this.UpdateBasicStatBar(_loc2_.hp,_loc2_.currentHp,MovieClip(_loc8_.getChildByName("hp_value")),MovieClip(_loc8_.getChildByName("hp_bar")));
            this.UpdateBasicStatBar(_loc2_.mp,_loc2_.currentMp,MovieClip(_loc8_.getChildByName("mp_value")),MovieClip(_loc8_.getChildByName("mp_bar")));
            _loc6_++;
         }
      }
      
      public function SetSwapButtonsActive(param1:Boolean) : void
      {
         var _loc2_:MovieClip = null;
         var _loc3_:int = 0;
         var _loc4_:MovieClip = null;
         var _loc5_:MovieClip = null;
         _loc2_ = this._player1AlienSwapMc;
         _loc3_ = 0;
         while(_loc3_ < 3)
         {
            _loc5_ = MovieClip(_loc2_.getChildByName("alien" + (_loc3_ + 1)));
            _loc4_ = MovieClip(_loc5_.getChildByName("hitArea_mc"));
            _loc4_.visible = param1 && _loc4_.buttonMode;
            _loc3_++;
         }
         _loc2_ = this._player2AlienSwapMc;
         _loc3_ = 0;
         while(_loc3_ < 3)
         {
            _loc5_ = MovieClip(_loc2_.getChildByName("alien" + (_loc3_ + 1)));
            _loc4_ = MovieClip(_loc5_.getChildByName("hitArea_mc"));
            _loc4_.visible = param1 && _loc4_.buttonMode;
            _loc3_++;
         }
      }
      
      private function ShowP1StatsChangeIndicators(param1:String) : void
      {
         var _loc2_:MovieClip = null;
         var _loc3_:Array = null;
         var _loc4_:String = null;
         var _loc5_:String = null;
         var _loc6_:MovieClip = null;
         var _loc7_:int = 0;
         this._secondaryStatsAreAfected = false;
         if(param1 != "")
         {
            _loc2_ = this._player1AlienStatsMc;
            _loc3_ = param1.split(",");
            _loc7_ = 0;
            while(_loc7_ < _loc3_.length)
            {
               _loc5_ = String(_loc3_[_loc7_]).substring(1,String(_loc3_[_loc7_]).length);
               if(_loc5_ == "hp" || _loc5_ == "mp")
               {
                  _loc6_ = MovieClip(_loc2_.getChildByName(_loc5_ + "Indicator"));
               }
               else
               {
                  _loc6_ = MovieClip(MovieClip(_loc2_.getChildByName("stats")).getChildByName(_loc5_ + "Indicator"));
               }
               if(_loc6_ != null)
               {
                  _loc4_ = String(_loc3_[_loc7_]).substring(0,1);
                  this._secondaryStatsAreAfected = true;
                  if(_loc4_ == "+")
                  {
                     _loc6_.gotoAndStop("down");
                     _loc6_.gotoAndStop("up");
                  }
                  else
                  {
                     _loc6_.gotoAndStop("up");
                     _loc6_.gotoAndStop("down");
                  }
                  _loc6_.visible = true;
               }
               _loc7_++;
            }
         }
      }
      
      public function SetP1StatsAlienStats(param1:Alien) : void
      {
         var _loc2_:MovieClip = null;
         _loc2_ = MovieClip(this._player1AlienStatsMc.getChildByName("stats"));
         this.UpdateStatBar(param1.alienInfo.maxStr,param1.totalStrength,MovieClip(_loc2_.getChildByName("str_value")),MovieClip(_loc2_.getChildByName("strBar")));
         this.UpdateStatBar(param1.alienInfo.maxDef,param1.totalDefense,MovieClip(_loc2_.getChildByName("def_value")),MovieClip(_loc2_.getChildByName("defBar")));
         this.UpdateStatBar(param1.alienInfo.maxAgl,param1.totalAgility,MovieClip(_loc2_.getChildByName("agl_value")),MovieClip(_loc2_.getChildByName("aglBar")));
      }
      
      public function showFxOnAlienOption(param1:Function) : void
      {
         var _loc2_:MovieClip = null;
         var _loc3_:MovieClip = null;
         var _loc4_:Alien = null;
         this._onItemFxEnd = param1;
         _loc2_ = MovieClip(MovieClip(this._aliensMenu.getChildByName("option" + (this._alienSelectedIndex + 1))).getChildByName("itemFx"));
         _loc2_.addEventListener("itemFxEnd",this.onItemFxEnd);
         _loc2_.gotoAndPlay(2);
         _loc3_ = MovieClip(MovieClip(this._aliensMenu.getChildByName("option" + (this._alienSelectedIndex + 1))).getChildByName("base"));
         _loc4_ = this._battle.GetPlayerAlienByIndex(1,this._alienSelectedIndex);
         _loc3_.getChildByName("altered").visible = _loc4_.isAffectedByEnemyStateEffect();
         this.UpdateSwapAliens(1);
         if(_loc4_.currentHp > 0)
         {
            _loc3_.gotoAndStop("alien");
         }
      }
      
      private function onItemFxEnd(param1:Event) : void
      {
         var _loc2_:Function = null;
         MovieClip(param1.target).removeEventListener("itemFxEnd",this.onItemFxEnd);
         if(this._onItemFxEnd != null)
         {
            _loc2_ = this._onItemFxEnd;
            this._onItemFxEnd = null;
            _loc2_();
         }
      }
      
      public function UpdateP1ActionsMenusActive() : void
      {
         var _loc1_:Alien = null;
         _loc1_ = this._battle.GetPlayerAlien(1);
         if(_loc1_.SearchEffect(EffectsFactory.PARALYZE))
         {
            MovieClip(this._actionsButtonsMc.getChildByName("attack_btn")).getChildByName("hitArea_mc").visible = false;
            MovieClip(this._actionsButtonsMc.getChildByName("attack_btn")).gotoAndStop("blocked");
            this._attackButtonState = "blocked";
         }
         else
         {
            MovieClip(this._actionsButtonsMc.getChildByName("attack_btn")).getChildByName("hitArea_mc").visible = true;
            MovieClip(this._actionsButtonsMc.getChildByName("attack_btn")).gotoAndStop("idle");
            this._attackButtonState = "idle";
         }
         if(_loc1_.SearchEffect(EffectsFactory.TAUNT))
         {
            MovieClip(this._actionsButtonsMc.getChildByName("defend_btn")).getChildByName("hitArea_mc").visible = false;
            MovieClip(this._actionsButtonsMc.getChildByName("defend_btn")).gotoAndStop("blocked");
            this._defenseButtonState = "blocked";
         }
         else
         {
            MovieClip(this._actionsButtonsMc.getChildByName("defend_btn")).getChildByName("hitArea_mc").visible = true;
            MovieClip(this._actionsButtonsMc.getChildByName("defend_btn")).gotoAndStop("idle");
            this._defenseButtonState = "idle";
         }
      }
      
      public function Destroy() : void
      {
         var _loc1_:MovieClip = null;
         var _loc2_:int = 0;
         var _loc3_:MovieClip = null;
         var _loc4_:MovieClip = null;
         if(this._alienMarker1)
         {
            if(this._alienMarker1.parent != null)
            {
               this._alienMarker1.parent.removeChild(this._alienMarker1);
            }
            this._alienMarker1 = null;
         }
         if(this._alienMarker2)
         {
            if(this._alienMarker2.parent != null)
            {
               this._alienMarker2.parent.removeChild(this._alienMarker2);
            }
            this._alienMarker2 = null;
         }
         this._effectsHUDPlayer1.Destroy();
         this._effectsHUDPlayer2.Destroy();
         this._effectsDisplayer.Destroy();
         this._skillDisplayer.Destroy();
         if(this._blocker.parent != null)
         {
            this._blocker.parent.removeChild(this._blocker);
         }
         if(this._view.parent != null)
         {
            this._view.parent.removeChild(this._view);
         }
         this._attackMenuMc.removeEventListener("menuOutOver",this.onMenuOutOver);
         this._defenseMenuMc.removeEventListener("menuOutOver",this.onMenuOutOver);
         this._itemsMenu.removeEventListener("menuOutOver",this.onMenuOutOver);
         this._aliensMenu.removeEventListener("menuOutOver",this.onMenuOutOver);
         this._menuHider.removeEventListener(MouseEvent.CLICK,this.onMenuHiderClick);
         this._menuHider = null;
         this._shadow = null;
         this.DestroyActionButtons();
         _loc2_ = 1;
         while(_loc2_ <= 4)
         {
            _loc1_ = MovieClip(MovieClip(this._attackMenuMc.getChildByName("option" + _loc2_)).getChildByName("hitArea_mc"));
            _loc1_.removeEventListener(MouseEvent.CLICK,this.onOptionSelected);
            _loc1_.removeEventListener(MouseEvent.ROLL_OVER,this.onOptionRollOver);
            _loc1_.removeEventListener(MouseEvent.ROLL_OUT,this.onOptionRollOut);
            _loc1_.removeEventListener(MouseEvent.ROLL_OUT,this.onOptionRollOut);
            MovieClip(MovieClip(this._attackMenuMc.getChildByName("option" + _loc2_)).getChildByName("base")).removeEventListener("outEnd",this.onAttackOutEnd);
            _loc2_++;
         }
         _loc2_ = 1;
         while(_loc2_ <= 4)
         {
            _loc1_ = MovieClip(MovieClip(this._defenseMenuMc.getChildByName("option" + _loc2_)).getChildByName("hitArea_mc"));
            _loc1_.removeEventListener(MouseEvent.CLICK,this.onOptionSelected);
            _loc1_.removeEventListener(MouseEvent.ROLL_OVER,this.onOptionRollOver);
            _loc1_.removeEventListener(MouseEvent.ROLL_OUT,this.onOptionRollOut);
            _loc1_.removeEventListener(MouseEvent.ROLL_OUT,this.onOptionRollOut);
            MovieClip(MovieClip(this._defenseMenuMc.getChildByName("option" + _loc2_)).getChildByName("base")).removeEventListener("outEnd",this.onDefenseOutEnd);
            _loc2_++;
         }
         MovieClip(MovieClip(this._itemsMenu.getChildByName("upBtn")).getChildByName("hitArea_mc")).removeEventListener(MouseEvent.CLICK,this.onItemsMenuScrollUpClick);
         MovieClip(MovieClip(this._itemsMenu.getChildByName("upBtn")).getChildByName("hitArea_mc")).removeEventListener(MouseEvent.MOUSE_OVER,this.onItemsMenuScrollOver);
         MovieClip(MovieClip(this._itemsMenu.getChildByName("upBtn")).getChildByName("hitArea_mc")).removeEventListener(MouseEvent.MOUSE_OUT,this.onItemsMenuScrollOut);
         MovieClip(MovieClip(this._itemsMenu.getChildByName("downBtn")).getChildByName("hitArea_mc")).removeEventListener(MouseEvent.CLICK,this.onItemsMenuScrollDownClick);
         MovieClip(MovieClip(this._itemsMenu.getChildByName("downBtn")).getChildByName("hitArea_mc")).removeEventListener(MouseEvent.MOUSE_OVER,this.onItemsMenuScrollOver);
         MovieClip(MovieClip(this._itemsMenu.getChildByName("downBtn")).getChildByName("hitArea_mc")).removeEventListener(MouseEvent.MOUSE_OUT,this.onItemsMenuScrollOut);
         _loc2_ = 1;
         while(_loc2_ <= 4)
         {
            _loc1_ = MovieClip(MovieClip(this._itemsMenu.getChildByName("option" + _loc2_)).getChildByName("hitArea_mc"));
            _loc1_.removeEventListener(MouseEvent.CLICK,this.onItemSelected);
            _loc1_.removeEventListener(MouseEvent.ROLL_OVER,this.onItemRollOver);
            _loc1_.removeEventListener(MouseEvent.ROLL_OUT,this.onItemRollOut);
            MovieClip(MovieClip(this._itemsMenu.getChildByName("option" + _loc2_)).getChildByName("base")).removeEventListener("outEnd",this.onItemOutEnd);
            _loc2_++;
         }
         _loc2_ = 1;
         while(_loc2_ <= 4)
         {
            _loc1_ = MovieClip(MovieClip(this._aliensMenu.getChildByName("option" + _loc2_)).getChildByName("hitArea_mc"));
            _loc1_.removeEventListener(MouseEvent.CLICK,this.onAlienSelected);
            _loc1_.removeEventListener(MouseEvent.ROLL_OVER,this.onAlienRollOver);
            _loc1_.removeEventListener(MouseEvent.ROLL_OUT,this.onAlienRollOut);
            MovieClip(MovieClip(this._aliensMenu.getChildByName("option" + _loc2_)).getChildByName("base")).removeEventListener("outEnd",this.onAlienOutEnd);
            _loc2_++;
         }
         _loc3_ = this._player1AlienSwapMc;
         _loc2_ = 0;
         while(_loc2_ < 3)
         {
            _loc4_ = MovieClip(_loc3_.getChildByName("alien" + (_loc2_ + 1)));
            _loc1_ = MovieClip(_loc4_.getChildByName("hitArea_mc"));
            _loc1_.removeEventListener(MouseEvent.CLICK,this.onSwapButtonClick);
            _loc1_.removeEventListener(MouseEvent.MOUSE_OVER,this.onSwapButtonRollOver);
            _loc1_.removeEventListener(MouseEvent.MOUSE_OUT,this.onSwapButtonRollOut);
            _loc2_++;
         }
         _loc3_ = this._player2AlienSwapMc;
         _loc2_ = 0;
         while(_loc2_ < 3)
         {
            _loc4_ = MovieClip(_loc3_.getChildByName("alien" + (_loc2_ + 1)));
            _loc1_ = MovieClip(_loc4_.getChildByName("hitArea_mc"));
            _loc1_.removeEventListener(MouseEvent.MOUSE_OVER,this.onSwapButtonRollOver);
            _loc1_.removeEventListener(MouseEvent.MOUSE_OUT,this.onSwapButtonRollOut);
            _loc2_++;
         }
         this._view = null;
         this._itemsMenu = null;
         this._aliensMenu = null;
         this._actionsButtonsMc = null;
         this._player1AlienInfoMc = null;
         this._player1AlienStatsMc = null;
         this._player1AlienSwapMc = null;
         this._player2AlienInfoMc = null;
         this._player2AlienStatsMc = null;
         this._player2AlienSwapMc = null;
         this._effectsHUDPlayer1 = null;
         this._effectsHUDPlayer2 = null;
         this._skillDisplayer = null;
         this._blocker = null;
      }
      
      public function HideView() : void
      {
         this._view.visible = false;
         this._alienMarker1.visible = false;
         this._alienMarker2.visible = false;
      }
      
      private function DestroyActionButtons() : void
      {
         var _loc1_:MovieClip = null;
         MovieClip(this._actionsButtonsMc.getChildByName("attack_btn")).removeEventListener("outEnd",this.onAttackButtonOutEnd);
         _loc1_ = MovieClip(MovieClip(this._actionsButtonsMc.getChildByName("attack_btn")).getChildByName("hitArea_mc"));
         _loc1_.removeEventListener(MouseEvent.CLICK,this.onAttackButtonClick);
         _loc1_.removeEventListener(MouseEvent.MOUSE_OVER,this.onActionButtonOver);
         _loc1_.removeEventListener(MouseEvent.MOUSE_OUT,this.onActionButtonOut);
         MovieClip(this._actionsButtonsMc.getChildByName("defend_btn")).removeEventListener("outEnd",this.onDefenseButtonOutEnd);
         _loc1_ = MovieClip(MovieClip(this._actionsButtonsMc.getChildByName("defend_btn")).getChildByName("hitArea_mc"));
         _loc1_.removeEventListener(MouseEvent.CLICK,this.onDefenseButtonClick);
         _loc1_.removeEventListener(MouseEvent.MOUSE_OVER,this.onActionButtonOver);
         _loc1_.removeEventListener(MouseEvent.MOUSE_OUT,this.onActionButtonOut);
         MovieClip(this._actionsButtonsMc.getChildByName("item_btn")).removeEventListener("outEnd",this.onItemButtonOutEnd);
         _loc1_ = MovieClip(MovieClip(this._actionsButtonsMc.getChildByName("item_btn")).getChildByName("hitArea_mc"));
         _loc1_.removeEventListener(MouseEvent.CLICK,this.onItemsButtonClick);
         _loc1_.removeEventListener(MouseEvent.MOUSE_OVER,this.onActionButtonOver);
         _loc1_.removeEventListener(MouseEvent.MOUSE_OUT,this.onActionButtonOut);
      }
   }
}

